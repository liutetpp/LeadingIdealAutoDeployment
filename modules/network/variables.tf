variable "resource_group_name" {
  description = "资源组名称"
  type        = string
}

variable "location" {
  description = "部署区域"
  type        = string
}

variable "region_short" {
  description = "区域缩写 (gwc / we)"
  type        = string
}

variable "system_short" {
  description = "业务系统拼音缩写"
  type        = string
}

variable "vnet_address_space" {
  description = "VNet 地址空间列表"
  type        = list(string)
}

variable "subnets" {
  description = "子网定义 map"
  type = map(object({
    address_prefix = string
  }))
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
