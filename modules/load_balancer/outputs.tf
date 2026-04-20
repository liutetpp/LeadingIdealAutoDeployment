output "lb_id" {
  description = "Load Balancer 资源 ID"
  value       = azurerm_lb.this.id
}

output "lb_name" {
  description = "Load Balancer 名称"
  value       = azurerm_lb.this.name
}

output "private_ip_address" {
  description = "LB Frontend 私网 IP"
  value       = azurerm_lb.this.frontend_ip_configuration[0].private_ip_address
}

output "backend_pool_id" {
  description = "后端地址池 ID"
  value       = azurerm_lb_backend_address_pool.this.id
}
