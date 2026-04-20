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
  description = "Application Gateway 专用子网 ID"
  type        = string
}

variable "ssl_certificate_name" {
  description = "SSL 证书名称（可选）"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
