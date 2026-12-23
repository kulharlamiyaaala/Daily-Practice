variable "location" {
  type        = string
  description = "Azure region to deploy resources into"
  default     = "eastus"
}

variable "prefix" {
  type        = string
  description = "Prefix for all resource names"
  default     = "contoso"
}

variable "hub_vnet_cidr" {
  type        = list(string)
  description = "CIDR range for Azure Hub VNet"
  default     = ["10.0.0.0/16"]
}

variable "prod_spoke_vnet_cidr" {
  type        = string
  description = "CIDR range for Production Spoke VNet"
  default     = "10.1.0.0/16"
}

variable "dev_spoke_vnet_cidr" {
  type        = string
  description = "CIDR range for Dev Spoke VNet"
  default     = "10.2.0.0/16"
}

variable "test_spoke_vnet_cidr" {
  type        = string
  description = "CIDR range for Test Spoke VNet"
  default     = "10.3.0.0/16"
}

variable "enable_vpn_gateway" {
  type        = bool
  description = "Whether to deploy the VPN Gateway in Hub (deployment takes ~25 mins on Azure)"
  default     = false
}

variable "deploy_isolated_spokes" {
  type        = bool
  description = "Whether to deploy Dev and Test isolated spokes"
  default     = true
}

variable "vm_size" {
  type        = string
  description = "Virtual Machine size for the multi-tier Axion workloads"
  default     = "Standard_B2s"
}

variable "admin_username" {
  type        = string
  description = "Administrator username for Linux VMs"
  default     = "azureuser"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
  default = {
    Environment = "LandingZone"
    Application = "Axion-Petroleum-IoT"
    ManagedBy   = "Terraform"
    Compliance  = "PCI-DSS"
  }
}
