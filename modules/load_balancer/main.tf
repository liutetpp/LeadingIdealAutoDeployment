# ============================================================
# modules/load_balancer/main.tf — 内部 Standard Load Balancer
# ============================================================

resource "azurerm_lb" "this" {
  name                = "${var.system_short}-lb-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "frontend-${var.system_short}-001"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_lb_backend_address_pool" "this" {
  name            = "bepool-${var.system_short}-001-${var.region_short}"
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_lb_probe" "http" {
  loadbalancer_id = azurerm_lb.this.id
  name            = "probe-http-${var.system_short}"
  protocol        = "Http"
  port            = 80
  request_path    = "/health"
}

resource "azurerm_lb_rule" "http" {
  loadbalancer_id                = azurerm_lb.this.id
  name                           = "rule-http-${var.system_short}-001"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "frontend-${var.system_short}-001"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.http.id
  enable_floating_ip             = false
  idle_timeout_in_minutes        = 4
  load_distribution              = "Default"
}

resource "azurerm_lb_rule" "https" {
  loadbalancer_id                = azurerm_lb.this.id
  name                           = "rule-https-${var.system_short}-001"
  protocol                       = "Tcp"
  frontend_port                  = 443
  backend_port                   = 443
  frontend_ip_configuration_name = "frontend-${var.system_short}-001"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.http.id
  enable_floating_ip             = false
  idle_timeout_in_minutes        = 4
  load_distribution              = "Default"
}

# 将 VM NIC 关联到后端地址池
resource "azurerm_network_interface_backend_address_pool_association" "this" {
  count                   = length(var.backend_vm_ids)
  network_interface_id    = var.backend_nic_ids[count.index]
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id
}
