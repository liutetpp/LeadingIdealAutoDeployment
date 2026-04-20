output "peering_id" {
  description = "VNet 对等连接 ID"
  value       = azurerm_virtual_network_peering.this.id
}
