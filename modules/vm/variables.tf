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

variable "subnet_id" {
  description = "VM NIC 关联的子网 ID"
  type        = string
}

variable "vm_count" {
  description = "VM 数量"
  type        = number
  default     = 2
}

variable "vm_size" {
  description = "VM 规格"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "admin_username" {
  description = "管理员用户名"
  type        = string
}

variable "admin_password" {
  description = "管理员密码"
  type        = string
  sensitive   = true
}

variable "identity_ids" {
  description = "用户分配托管标识 ID 列表"
  type        = list(string)
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
