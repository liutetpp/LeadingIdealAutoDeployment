# ============================================================
# 根模块输出
# ============================================================

output "hub_vnet_id" {
  description = "Hub VNet ID"
  value       = module.hub_network.vnet_id
}

output "hub_subnet_ids" {
  description = "Hub 子网 ID 映射"
  value       = module.hub_network.subnet_ids
}

output "account_vnet_id" {
  description = "账户系统 VNet ID"
  value       = module.account_network.vnet_id
}

output "ota_vnet_id" {
  description = "OTA 系统 VNet ID"
  value       = module.ota_network.vnet_id
}

output "entertainment_vnet_id" {
  description = "娱乐系统 VNet ID"
  value       = module.entertainment_network.vnet_id
}

output "sales_order_vnet_id" {
  description = "销售订单系统 VNet ID"
  value       = module.sales_order_network.vnet_id
}

output "after_sales_vnet_id" {
  description = "售后服务系统 VNet ID"
  value       = module.after_sales_network.vnet_id
}

output "hub_app_gateway_public_ip" {
  description = "Hub Application Gateway 公网 IP"
  value       = module.hub_app_gateway.public_ip_address
}

output "account_lb_private_ip" {
  description = "账户系统 Load Balancer 私网 IP"
  value       = module.account_lb.private_ip_address
}

output "ota_lb_private_ip" {
  description = "OTA 系统 Load Balancer 私网 IP"
  value       = module.ota_lb.private_ip_address
}

output "entertainment_lb_private_ip" {
  description = "娱乐系统 Load Balancer 私网 IP"
  value       = module.entertainment_lb.private_ip_address
}

output "sales_order_lb_private_ip" {
  description = "销售订单系统 Load Balancer 私网 IP"
  value       = module.sales_order_lb.private_ip_address
}

output "after_sales_lb_private_ip" {
  description = "售后服务系统 Load Balancer 私网 IP"
  value       = module.after_sales_lb.private_ip_address
}

output "user_assigned_identity_id" {
  description = "用户分配托管标识 ID"
  value       = module.identity.user_assigned_identity_id
}

output "user_assigned_identity_principal_id" {
  description = "用户分配托管标识 Principal ID"
  value       = module.identity.principal_id
}

output "account_postgresql_fqdn" {
  description = "账户系统 PostgreSQL FQDN"
  value       = module.account_postgresql.fqdn
  sensitive   = true
}

output "ota_postgresql_fqdn" {
  description = "OTA 系统 PostgreSQL FQDN"
  value       = module.ota_postgresql.fqdn
  sensitive   = true
}

output "entertainment_postgresql_fqdn" {
  description = "娱乐系统 PostgreSQL FQDN"
  value       = module.entertainment_postgresql.fqdn
  sensitive   = true
}

output "sales_order_postgresql_fqdn" {
  description = "销售订单系统 PostgreSQL FQDN"
  value       = module.sales_order_postgresql.fqdn
  sensitive   = true
}

output "after_sales_postgresql_fqdn" {
  description = "售后服务系统 PostgreSQL FQDN"
  value       = module.after_sales_postgresql.fqdn
  sensitive   = true
}
