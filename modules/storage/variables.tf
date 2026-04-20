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

variable "allowed_subnet_ids" {
  description = "允许访问 Storage 的子网 ID 列表"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
