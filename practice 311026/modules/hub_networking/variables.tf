variable "resource_group_name" {
  description = "Resource Group name for Hub Networking"
  type        = string
}

variable "location" {
  description = "Azure region for Hub resources"
  type        = string
}

variable "tags" {
  description = "Tags to assign to resources"
  type        = map(string)
  default     = {}
}

variable "hub_vnet_name" {
  description = "Name of Hub Virtual Network"
  type        = string
  default     = "vnet-hub-core"
}

variable "hub_address_space" {
  description = "Address space for Hub VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "management_subnet_prefix" {
  description = "CIDR for Management Subnet (Jump Box)"
  type        = string
  default     = "10.0.0.0/24"
}

variable "firewall_subnet_prefix" {
  description = "CIDR for AzureFirewallSubnet (min /26)"
  type        = string
  default     = "10.0.1.0/26"
}

variable "gateway_subnet_prefix" {
  description = "CIDR for GatewaySubnet (min /27, diagram specifies 10.0.2.0/24)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "bastion_subnet_prefix" {
  description = "CIDR for AzureBastionSubnet (min /26)"
  type        = string
  default     = "10.0.3.0/26"
}

variable "enable_bastion" {
  description = "Whether to deploy Azure Bastion Host"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Whether to deploy Virtual Network Gateway for S2S VPN"
  type        = bool
  default     = true
}

variable "enable_expressroute_gateway" {
  description = "Whether to deploy ExpressRoute Gateway"
  type        = bool
  default     = true
}

variable "onprem_gateway_ip" {
  description = "Public IP of On-premises Customer Edge (CE) Router"
  type        = string
  default     = "203.0.113.1"
}

variable "onprem_address_spaces" {
  description = "Address spaces in On-premises Datacenter"
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "vpn_shared_key" {
  description = "Pre-shared key for IPsec Site-to-Site VPN"
  type        = string
  default     = "AzureCloudEnterpriseSecretKey2026!"
}

variable "admin_username" {
  description = "Admin username for Jump Box VM"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Admin password for Jump Box VM"
  type        = string
  default     = "P@ssw0rdAzure2026!"
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of central Log Analytics workspace"
  type        = string
}

