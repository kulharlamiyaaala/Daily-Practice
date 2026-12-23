variable "resource_group_name" {
  description = "Resource group for the Hub"
  type        = string
}

variable "location" {
  description = "Azure region for the Hub"
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the Hub VNet"
  type        = string
  default     = "vnet-hub"
}

variable "hub_address_space" {
  description = "Address space for Hub VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "firewall_subnet_prefix" {
  description = "CIDR prefix for AzureFirewallSubnet (min /26)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "bastion_subnet_prefix" {
  description = "CIDR prefix for AzureBastionSubnet (min /26)"
  type        = string
  default     = "10.0.3.0/24"
}

variable "gateway_subnet_prefix" {
  description = "CIDR prefix for GatewaySubnet (min /27)"
  type        = string
  default     = "10.0.4.0/24"
}

variable "shared_services_subnet_prefix" {
  description = "CIDR prefix for Shared Services Subnet"
  type        = string
  default     = "10.0.5.0/24"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

