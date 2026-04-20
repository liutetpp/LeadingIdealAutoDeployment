output "server_id" {
  description = "PostgreSQL Flexible Server 资源 ID"
  value       = azurerm_postgresql_flexible_server.this.id
}

output "server_name" {
  description = "PostgreSQL Flexible Server 名称"
  value       = azurerm_postgresql_flexible_server.this.name
}

output "fqdn" {
  description = "PostgreSQL Server FQDN"
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "database_name" {
  description = "应用数据库名称"
  value       = azurerm_postgresql_flexible_server_database.app_db.name
}
