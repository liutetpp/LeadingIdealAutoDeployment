output "vnet_id" {
  description = "VNet 资源 ID"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "VNet 名称"
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "子网 ID 映射"
  value       = { for k, v in azurerm_subnet.this : k => v.id }
}

output "subnet_names" {
  description = "子网名称映射"
  value       = { for k, v in azurerm_subnet.this : k => v.name }
}

output "nsg_ids" {
  description = "NSG ID 映射"
  value       = { for k, v in azurerm_network_security_group.this : k => v.id }
}

output "private_dns_zone_id" {
  description = "PostgreSQL Private DNS Zone ID（仅 Hub 输出）"
  value       = length(azurerm_private_dns_zone.postgresql) > 0 ? azurerm_private_dns_zone.postgresql[0].id : null
}
