# ============================================================
# modules/network/main.tf — 通用 VNet + 子网模块
# ============================================================

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.system_short}-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.vnet_address_space

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "snet-${var.system_short}-${each.key}-001-${var.region_short}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value.address_prefix]

  dynamic "delegation" {
    for_each = each.key == "data" ? [1] : []
    content {
      name = "postgresql-delegation"
      service_delegation {
        name    = "Microsoft.DBforPostgreSQL/flexibleServers"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
}

resource "azurerm_network_security_group" "this" {
  for_each = var.subnets

  name                = "nsg-${var.system_short}-${each.key}-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnets

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}

# ─── NSG 规则：应用子网允许 HTTP/HTTPS 入站 ──────────────────
resource "azurerm_network_security_rule" "allow_http_inbound" {
  for_each = { for k, v in var.subnets : k => v if k == "application" }

  name                        = "Allow-HTTP-HTTPS-Inbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = ["80", "443"]
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this[each.key].name
}

resource "azurerm_network_security_rule" "deny_all_inbound" {
  for_each = var.subnets

  name                        = "Deny-All-Inbound"
  priority                    = 4096
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this[each.key].name
}

# ─── Private DNS Zone（仅 Hub 创建）──────────────────────────
resource "azurerm_private_dns_zone" "postgresql" {
  count               = var.system_short == "hub" ? 1 : 0
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}
