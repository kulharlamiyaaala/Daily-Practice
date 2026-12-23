variable "resource_group_name" {
  description = "Resource Group Name for Edge Services"
  type        = string
}

variable "location" {
  description = "Azure region for Edge resource group"
  type        = string
}

variable "tags" {
  description = "Tags for Edge resources"
  type        = map(string)
  default     = {}
}

variable "frontdoor_profile_name" {
  description = "Name of Azure Front Door profile"
  type        = string
  default     = "afd-global-edge"
}

variable "frontdoor_sku" {
  description = "SKU for Front Door profile (Standard_AzureFrontDoor or Premium_AzureFrontDoor)"
  type        = string
  default     = "Premium_AzureFrontDoor"
}

variable "backend_appgw_prod_fqdn" {
  description = "FQDN or Public IP of the Prod Spoke Application Gateway"
  type        = string
}

variable "enable_ddos_protection" {
  description = "Whether to create a DDoS Network Protection Plan"
  type        = bool
  default     = true
}

