# ============================================================
# 全局变量
# ============================================================

variable "subscription_id" {
  description = "Azure 订阅 ID"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD 租户 ID"
  type        = string
}

variable "environment" {
  description = "部署环境 (prod / staging / dev)"
  type        = string
  default     = "prod"
}

variable "primary_region" {
  description = "主区域 (Germany West Central)"
  type        = string
  default     = "germanywestcentral"
}

variable "secondary_region" {
  description = "次区域 (West Europe)"
  type        = string
  default     = "westeurope"
}

variable "primary_region_short" {
  description = "主区域缩写"
  type        = string
  default     = "gwc"
}

variable "secondary_region_short" {
  description = "次区域缩写"
  type        = string
  default     = "we"
}

# ============================================================
# 网络变量
# ============================================================

variable "hub_vnet_address_space" {
  description = "Hub VNet 地址空间"
  type        = string
  default     = "10.0.0.0/16"
}

variable "hub_subnets" {
  description = "Hub 子网定义"
  type = map(object({
    address_prefix = string
  }))
  default = {
    internet_gateway = { address_prefix = "10.0.1.0/24" }
    shared_service   = { address_prefix = "10.0.2.0/24" }
    management       = { address_prefix = "10.0.3.0/24" }
  }
}

variable "account_vnet_address_space" {
  description = "账户系统 Spoke VNet 地址空间"
  type        = string
  default     = "10.1.0.0/16"
}

variable "ota_vnet_address_space" {
  description = "OTA 系统 Spoke VNet 地址空间"
  type        = string
  default     = "10.2.0.0/16"
}

variable "entertainment_vnet_address_space" {
  description = "娱乐系统 Spoke VNet 地址空间"
  type        = string
  default     = "10.3.0.0/16"
}

variable "sales_order_vnet_address_space" {
  description = "销售订单系统 Spoke VNet 地址空间"
  type        = string
  default     = "10.4.0.0/16"
}

variable "after_sales_vnet_address_space" {
  description = "售后服务系统 Spoke VNet 地址空间"
  type        = string
  default     = "10.5.0.0/16"
}

# ============================================================
# VM 规格变量
# ============================================================

variable "vm_admin_username" {
  description = "VM 管理员用户名"
  type        = string
  default     = "azureadmin"
}

variable "vm_admin_password" {
  description = "VM 管理员密码"
  type        = string
  sensitive   = true
}

variable "vm_size_app" {
  description = "应用层 VM 规格"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "vm_size_mgmt" {
  description = "管理节点 VM 规格"
  type        = string
  default     = "Standard_D2s_v5"
}

# ============================================================
# PostgreSQL 变量
# ============================================================

variable "pg_admin_username" {
  description = "PostgreSQL 管理员用户名"
  type        = string
  default     = "pgadmin"
}

variable "pg_admin_password" {
  description = "PostgreSQL 管理员密码"
  type        = string
  sensitive   = true
}

variable "pg_sku_name" {
  description = "PostgreSQL SKU"
  type        = string
  default     = "GP_Standard_D4s_v3"
}

variable "pg_storage_mb" {
  description = "PostgreSQL 存储大小 (MB)"
  type        = number
  default     = 131072
}

variable "pg_version" {
  description = "PostgreSQL 版本"
  type        = string
  default     = "15"
}

# ============================================================
# 标签
# ============================================================

variable "common_tags" {
  description = "全局公共标签"
  type        = map(string)
  default = {
    ManagedBy   = "Terraform"
    Environment = "prod"
    Project     = "LeadingIdeal"
  }
}
