variable "peering_name" {
  description = "对等连接名称"
  type        = string
}

variable "resource_group_name" {
  description = "资源组名称"
  type        = string
}

variable "local_vnet_id" {
  description = "本地 VNet ID"
  type        = string
}

variable "remote_vnet_id" {
  description = "远端 VNet ID"
  type        = string
}

variable "allow_forwarded_traffic" {
  description = "允许转发流量"
  type        = bool
  default     = true
}

variable "allow_gateway_transit" {
  description = "允许网关中转"
  type        = bool
  default     = false
}

variable "use_remote_gateways" {
  description = "使用远程网关"
  type        = bool
  default     = false
}
