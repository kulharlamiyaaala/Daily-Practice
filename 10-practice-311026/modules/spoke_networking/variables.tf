variable "environment" {
  description = "Environment name (e.g. prod, dev)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group Name for the Spoke VNet"
  type        = string
}

variable "location" {
  description = "Azure region for the Spoke VNet"
  type        = string
}

variable "tags" {
  description = "Tags for Spoke resources"
  type        = map(string)
  default     = {}
}

variable "vnet_address_space" {
  description = "Address space for Spoke VNet (e.g. 10.1.0.0/16 or 10.2.0.0/16)"
  type        = list(string)
}

variable "appgw_subnet_prefix" {
  description = "CIDR for Application Gateway subnet"
  type        = string
}

variable "public_subnet_prefix" {
  description = "CIDR for Public Subnet (Load Balancer). Optional for dev."
  type        = string
  default     = ""
}

variable "web_subnet_prefix" {
  description = "CIDR for Web Subnet"
  type        = string
}

variable "app_subnet_prefix" {
  description = "CIDR for App Subnet"
  type        = string
}

variable "data_subnet_prefix" {
  description = "CIDR for Data Subnet"
  type        = string
}

variable "private_endpoints_subnet_prefix" {
  description = "CIDR for Private Endpoints Subnet (Optional)"
  type        = string
  default     = ""
}

variable "hub_vnet_id" {
  description = "Resource ID of the Hub Virtual Network"
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the Hub Virtual Network"
  type        = string
}

variable "hub_resource_group_name" {
  description = "Name of Hub Resource Group"
  type        = string
}

variable "firewall_private_ip" {
  description = "Private IP of Azure Firewall in Hub for next-hop routing"
  type        = string
}

variable "private_dns_zone_names" {
  description = "List or map of Private DNS zone names to link to this Spoke VNet"
  type        = map(string)
  default     = {}
}

