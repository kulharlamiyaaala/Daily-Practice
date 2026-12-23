variable "vnet_1_name" {
  description = "Name of the first Virtual Network"
  type        = string
}

variable "vnet_1_id" {
  description = "ID of the first Virtual Network"
  type        = string
}

variable "vnet_1_rg_name" {
  description = "Resource Group of the first Virtual Network"
  type        = string
}

variable "vnet_2_name" {
  description = "Name of the second Virtual Network"
  type        = string
}

variable "vnet_2_id" {
  description = "ID of the second Virtual Network"
  type        = string
}

variable "vnet_2_rg_name" {
  description = "Resource Group of the second Virtual Network"
  type        = string
}

variable "peering_name_1_to_2" {
  description = "Custom peering name from VNet 1 to VNet 2 (optional)"
  type        = string
  default     = null
}

variable "peering_name_2_to_1" {
  description = "Custom peering name from VNet 2 to VNet 1 (optional)"
  type        = string
  default     = null
}

variable "allow_virtual_network_access" {
  description = "Controls if VMs in one VNet can access VMs in the remote VNet"
  type        = bool
  default     = true
}

variable "allow_forwarded_traffic" {
  description = "Controls if forwarded traffic from remote VNet is allowed"
  type        = bool
  default     = true
}

variable "allow_gateway_transit" {
  description = "Controls gateway transit"
  type        = bool
  default     = false
}

variable "use_remote_gateways" {
  description = "Controls remote gateway usage"
  type        = bool
  default     = false
}

