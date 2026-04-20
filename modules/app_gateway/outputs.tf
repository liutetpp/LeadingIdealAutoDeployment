output "app_gateway_id" {
  description = "Application Gateway 资源 ID"
  value       = azurerm_application_gateway.this.id
}

output "app_gateway_name" {
  description = "Application Gateway 名称"
  value       = azurerm_application_gateway.this.name
}

output "public_ip_address" {
  description = "Application Gateway 公网 IP 地址"
  value       = azurerm_public_ip.this.ip_address
}

output "public_ip_id" {
  description = "公网 IP 资源 ID"
  value       = azurerm_public_ip.this.id
}

output "waf_policy_id" {
  description = "WAF 策略资源 ID"
  value       = azurerm_web_application_firewall_policy.this.id
}

output "backend_pool_id" {
  description = "后端地址池 ID"
  value       = tolist(azurerm_application_gateway.this.backend_address_pool)[0].id
}
