# ==============================================================================
# General & Region Settings
# ==============================================================================

variable "location" {
  description = "Primary Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Azure Active Directory Tenant ID"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "Enterprise-Architecture"
    ManagedBy   = "Terraform"
    Project     = "Azure-Hub-Spoke"
  }
}

# ==============================================================================
# Hub Network Addressing (10.0.0.0/16)
# ==============================================================================

variable "hub_vnet_address_space" {
  description = "Hub VNet CIDR block"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "hub_management_subnet_prefix" {
  description = "Management Subnet (Jump Box) CIDR"
  type        = string
  default     = "10.0.0.0/24"
}

variable "hub_firewall_subnet_prefix" {
  description = "AzureFirewallSubnet CIDR"
  type        = string
  default     = "10.0.1.0/26"
}

variable "hub_gateway_subnet_prefix" {
  description = "GatewaySubnet CIDR (as labeled in diagram 10.0.2.0/24)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "hub_bastion_subnet_prefix" {
  description = "AzureBastionSubnet CIDR"
  type        = string
  default     = "10.0.3.0/26"
}

# ==============================================================================
# Spoke Prod Network Addressing (10.1.0.0/16)
# ==============================================================================

variable "spoke_prod_vnet_address_space" {
  description = "Spoke Prod VNet CIDR block"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "spoke_prod_appgw_subnet_prefix" {
  description = "Prod Application Gateway Subnet CIDR"
  type        = string
  default     = "10.1.0.0/24"
}

variable "spoke_prod_public_subnet_prefix" {
  description = "Prod Public Subnet (Load Balancer) CIDR"
  type        = string
  default     = "10.1.1.0/24"
}

variable "spoke_prod_web_subnet_prefix" {
  description = "Prod Web Subnet CIDR"
  type        = string
  default     = "10.1.2.0/24"
}

variable "spoke_prod_app_subnet_prefix" {
  description = "Prod App Subnet CIDR"
  type        = string
  default     = "10.1.3.0/24"
}

variable "spoke_prod_data_subnet_prefix" {
  description = "Prod Data Subnet CIDR"
  type        = string
  default     = "10.1.4.0/24"
}

variable "spoke_prod_private_endpoints_subnet_prefix" {
  description = "Prod Private Endpoints Subnet CIDR"
  type        = string
  default     = "10.1.5.0/24"
}

# ==============================================================================
# Spoke Dev Network Addressing (10.2.0.0/16)
# ==============================================================================

variable "spoke_dev_vnet_address_space" {
  description = "Spoke Dev VNet CIDR block"
  type        = list(string)
  default     = ["10.2.0.0/16"]
}

variable "spoke_dev_appgw_subnet_prefix" {
  description = "Dev Application Gateway Subnet CIDR"
  type        = string
  default     = "10.2.0.0/24"
}

variable "spoke_dev_web_subnet_prefix" {
  description = "Dev Web Subnet CIDR"
  type        = string
  default     = "10.2.1.0/24"
}

variable "spoke_dev_app_subnet_prefix" {
  description = "Dev App Subnet CIDR"
  type        = string
  default     = "10.2.2.0/24"
}

variable "spoke_dev_data_subnet_prefix" {
  description = "Dev Data Subnet CIDR"
  type        = string
  default     = "10.2.3.0/24"
}

# ==============================================================================
# Hybrid Connectivity (On-Premises Datacenter)
# ==============================================================================

variable "onprem_gateway_ip" {
  description = "Public IP of On-premises Customer Edge (CE) Router"
  type        = string
  default     = "203.0.113.1"
}

variable "onprem_address_spaces" {
  description = "Address space for On-premises Datacenter"
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "vpn_shared_key" {
  description = "IPsec Site-to-Site VPN Pre-shared key"
  type        = string
  default     = "AzureCloudEnterpriseSecretKey2026!"
  sensitive   = true
}

# ==============================================================================
# Credentials & Resource Sizing
# ==============================================================================

variable "admin_username" {
  description = "Administrator username for VMs and Jump Box"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Administrator password for VMs and Jump Box"
  type        = string
  default     = "P@ssw0rdAzure2026!"
  sensitive   = true
}

variable "vm_count_per_tier" {
  description = "Number of VMs deployed per tier in Spokes"
  type        = number
  default     = 2
}

# ==============================================================================
# Feature Flags (Enables cost/deployment customization)
# ==============================================================================

variable "enable_bastion" {
  description = "Enable Azure Bastion PaaS"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Enable S2S VPN Virtual Network Gateway"
  type        = bool
  default     = true
}

variable "enable_expressroute_gateway" {
  description = "Enable ExpressRoute Gateway and Circuit"
  type        = bool
  default     = true
}

variable "enable_defender_for_cloud" {
  description = "Enable Microsoft Defender for Cloud Standard tier"
  type        = bool
  default     = true
}

variable "enable_ddos_protection" {
  description = "Enable DDoS Network Protection Plan"
  type        = bool
  default     = false # Set to true when required; incurs monthly fixed cost
}

