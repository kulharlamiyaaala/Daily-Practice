variable "resource_group_name" {
  type        = string
  description = "Name of the resource group for Hub networking"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
}

variable "prefix" {
  type        = string
  description = "Prefix for naming resources"
  default     = "contoso"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for Azure Hub VNet (default: 10.0.0.0/16)"
  default     = ["10.0.0.0/16"]
}

variable "firewall_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for AzureFirewallSubnet"
  default     = "10.0.1.0/24"
}

variable "bastion_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for AzureBastionSubnet"
  default     = "10.0.2.0/24"
}

variable "gateway_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for GatewaySubnet (VPN/ExpressRoute)"
  default     = "10.0.3.0/24"
}

variable "shared_services_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for Hub Shared Services"
  default     = "10.0.4.0/24"
}

variable "enable_vpn_gateway" {
  type        = bool
  description = "Whether to provision the VPN / ExpressRoute Gateway (takes ~25 mins to deploy on Azure)"
  default     = false
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics Workspace ID for diagnostic logs"
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
  default     = {}
}
