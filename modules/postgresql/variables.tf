variable "resource_group_name" {
  description = "资源组名称"
  type        = string
}

variable "location" {
  description = "部署区域"
  type        = string
}

variable "region_short" {
  description = "区域缩写"
  type        = string
}

variable "system_short" {
  description = "业务系统拼音缩写"
  type        = string
}

variable "delegated_subnet_id" {
  description = "PostgreSQL 委托子网 ID"
  type        = string
}

variable "private_dns_zone_id" {
  description = "PostgreSQL Private DNS Zone ID"
  type        = string
}

variable "admin_username" {
  description = "PostgreSQL 管理员用户名"
  type        = string
}

variable "admin_password" {
  description = "PostgreSQL 管理员密码"
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "PostgreSQL SKU"
  type        = string
  default     = "GP_Standard_D4s_v3"
}

variable "storage_mb" {
  description = "存储大小 (MB)"
  type        = number
  default     = 131072
}

variable "pg_version" {
  description = "PostgreSQL 版本"
  type        = string
  default     = "15"
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
