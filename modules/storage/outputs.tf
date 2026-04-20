output "storage_account_id" {
  description = "Storage Account 资源 ID"
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Storage Account 名称"
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Blob 服务主端点"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "primary_access_key" {
  description = "主访问密钥（敏感）"
  value       = azurerm_storage_account.this.primary_access_key
  sensitive   = true
}

output "system_assigned_identity_id" {
  description = "系统分配标识 Principal ID"
  value       = azurerm_storage_account.this.identity[0].principal_id
}
