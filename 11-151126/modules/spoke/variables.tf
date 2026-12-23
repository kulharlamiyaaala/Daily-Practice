variable "spoke_name" {
  type        = string
  description = "Name identifier of the spoke (e.g., prod, dev, test)"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for the spoke network"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vnet_cidr" {
  type        = string
  description = "VNet CIDR (e.g. 10.1.0.0/16 for Prod, 10.2.0.0/16 for Dev, 10.3.0.0/16 for Test)"
}

variable "ingress_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for Ingress / App Gateway"
  default     = null
}

variable "web_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for Tier 2 - Web"
}

variable "app_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for Tier 3 - Application"
}

variable "data_subnet_cidr" {
  type        = string
  description = "Subnet CIDR for Tier 4 - Data"
}

variable "hub_vnet_id" {
  type        = string
  description = "ID of the Hub Virtual Network for peering"
}

variable "hub_vnet_name" {
  type        = string
  description = "Name of the Hub Virtual Network for peering"
}

variable "hub_resource_group_name" {
  type        = string
  description = "Resource group where Hub VNet resides"
}

variable "firewall_private_ip" {
  type        = string
  description = "Private IP of Azure Firewall for UDR default route"
}

variable "bastion_subnet_cidr" {
  type        = string
  description = "Subnet CIDR of Azure Bastion for SSH admin access rules"
  default     = "10.0.2.0/24"
}

variable "tags" {
  type        = map(string)
  description = "Common tags"
  default     = {}
}
