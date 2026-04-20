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
  description = "LB Frontend 子网 ID"
  type        = string
}

variable "backend_vm_ids" {
  description = "后端 VM ID 列表"
  type        = list(string)
  default     = []
}

variable "backend_nic_ids" {
  description = "后端 NIC ID 列表（与 backend_vm_ids 顺序一致）"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
