# ============================================================
# modules/network/peering/main.tf — VNet 对等连接模块
# ============================================================

resource "azurerm_virtual_network_peering" "this" {
  name                         = var.peering_name
  resource_group_name          = var.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.local.name
  remote_virtual_network_id    = var.remote_vnet_id
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = var.allow_gateway_transit
  use_remote_gateways          = var.use_remote_gateways
  allow_virtual_network_access = true
}

data "azurerm_virtual_network" "local" {
  resource_group_name = var.resource_group_name
  name                = regex(".*virtualNetworks/([^/]+)$", var.local_vnet_id)[0]
}
