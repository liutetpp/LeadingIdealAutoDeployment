output "disk_ids" {
  description = "Managed Disk ID 列表"
  value       = azurerm_managed_disk.this[*].id
}

output "disk_names" {
  description = "Managed Disk 名称列表"
  value       = azurerm_managed_disk.this[*].name
}
