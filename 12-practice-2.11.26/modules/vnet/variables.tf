variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group where the VNet will be placed"
  type        = string
}

variable "location" {
  description = "Azure region for the VNet"
  type        = string
}

variable "address_space" {
  description = "Address space for the VNet (e.g. ['10.143.0.0/16'])"
  type        = list(string)
}

variable "subnets" {
  description = "Map of subnets to create inside this VNet"
  type = map(object({
    address_prefixes  = list(string)
    service_endpoints = optional(list(string), [])
  }))
  default = {}
}

variable "tags" {
  description = "Tags to attach to the VNet"
  type        = map(string)
  default     = {}
}
