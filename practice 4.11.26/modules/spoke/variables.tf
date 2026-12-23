variable "spoke_name" {
  description = "Name identifier for the Spoke (e.g., prod, dev, test)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group for this Spoke"
  type        = string
}

variable "location" {
  description = "Azure Region for this Spoke"
  type        = string
}

variable "spoke_address_space" {
  description = "Address space for this Spoke VNet"
  type        = list(string)
}

variable "subnets" {
  description = "CIDR prefixes for the 5-tier architecture"
  type = object({
    agw_waf = string
    web     = string
    app     = string
    data    = string
    pe      = string
  })
}

variable "hub_vnet_id" {
  description = "Resource ID of the Hub VNet"
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the Hub VNet"
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource Group of the Hub VNet"
  type        = string
}

variable "firewall_private_ip" {
  description = "Private IP of Azure Firewall in the Hub"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

