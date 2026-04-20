variable "resource_group_name" {
  description = "Identity 资源组名称"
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

variable "system_names" {
  description = "业务系统名称列表（用于创建 AAD 应用）"
  type        = list(string)
  default     = ["zh", "ota", "yl", "xsdd", "shfw"]
}

variable "storage_account_ids" {
  description = "需授权访问的 Storage Account ID 列表"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "公共标签"
  type        = map(string)
  default     = {}
}
