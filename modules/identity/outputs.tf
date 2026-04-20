output "user_assigned_identity_id" {
  description = "User Assigned Managed Identity 资源 ID"
  value       = azurerm_user_assigned_identity.app.id
}

output "principal_id" {
  description = "User Assigned Managed Identity Principal ID"
  value       = azurerm_user_assigned_identity.app.principal_id
}

output "client_id" {
  description = "User Assigned Managed Identity Client ID"
  value       = azurerm_user_assigned_identity.app.client_id
}

output "key_vault_id" {
  description = "Key Vault 资源 ID"
  value       = azurerm_key_vault.this.id
}

output "key_vault_uri" {
  description = "Key Vault URI"
  value       = azurerm_key_vault.this.vault_uri
}

output "aad_application_ids" {
  description = "各业务系统 AAD 应用 Client ID 映射"
  value       = { for k, v in azuread_application.systems : k => v.client_id }
}

output "service_principal_ids" {
  description = "各业务系统 Service Principal Object ID 映射"
  value       = { for k, v in azuread_service_principal.systems : k => v.object_id }
}
