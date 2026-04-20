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

variable "disk_count" {
  description = "数据磁盘数量"
  type        = number
  default     = 2
}

variable "disk_size_gb" {
  description = "每块磁盘大小 (GB)"
  type        = number
  default     = 256
}

variable "storage_account_type" {
  description = "磁盘存储类型"
  type        = string
  default     = "Premium_LRS"
}

variable "vm_ids" {
  description = "要挂载磁盘的 VM ID 列表"
  type        = list(string)
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
