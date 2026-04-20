output "vm_ids" {
  description = "VM 资源 ID 列表"
  value       = azurerm_linux_virtual_machine.this[*].id
}

output "vm_names" {
  description = "VM 名称列表"
  value       = azurerm_linux_virtual_machine.this[*].name
}

output "nic_ids" {
  description = "NIC 资源 ID 列表"
  value       = azurerm_network_interface.this[*].id
}

output "private_ip_addresses" {
  description = "VM 私网 IP 列表"
  value       = azurerm_network_interface.this[*].private_ip_address
}

output "availability_set_id" {
  description = "可用性集 ID"
  value       = azurerm_availability_set.this.id
}
