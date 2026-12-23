variable "location" {
  description = "Primary Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-modular-architecture"
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Dev"
    Project     = "Modular-Azure-PrivateLink"
    ManagedBy   = "Terraform"
  }
}

# -------------------------------------------------------------
# Generic VNets & Subnets Configuration
# -------------------------------------------------------------
variable "vnets" {
  description = "Generic map of VNets and their respective subnets"
  type = map(object({
    address_space = list(string)
    subnets = map(object({
      address_prefixes  = list(string)
      service_endpoints = optional(list(string), [])
    }))
  }))
}

# -------------------------------------------------------------
# Peering Configuration
# -------------------------------------------------------------
variable "enable_vnet_peering" {
  description = "Flag to enable bidirectional peering between Hub and Spoke VNets"
  type        = bool
  default     = true
}

# -------------------------------------------------------------
# Virtual Machine Configuration
# -------------------------------------------------------------
variable "vm_config" {
  description = "Generic configuration for the Virtual Machine in Spoke VNet"
  type = object({
    name                 = string
    vnet_key             = string
    subnet_key           = string
    size                 = string
    admin_username       = string
    admin_password       = optional(string)
    admin_ssh_public_key = optional(string)
    enable_public_ip     = bool
    create_nsg           = bool
    static_private_ip    = optional(string)
  })
}

# -------------------------------------------------------------
# Storage Account Configuration
# -------------------------------------------------------------
variable "storage_config" {
  description = "Generic configuration for Azure Storage Account and Containers"
  type = object({
    name                          = string
    account_tier                  = optional(string, "Standard")
    account_replication_type      = optional(string, "LRS")
    public_network_access_enabled = optional(bool, false)
    containers                    = list(string)
  })
}

# -------------------------------------------------------------
# Private Endpoint Configuration
# -------------------------------------------------------------
variable "private_endpoint_config" {
  description = "Configuration for the Private Endpoint"
  type = object({
    name              = string
    vnet_key          = string
    subnet_key        = string
    subresource_names = list(string)
    static_private_ip = optional(string)
  })
}

# -------------------------------------------------------------
# Private DNS Zone Configuration
# -------------------------------------------------------------
variable "dns_zone_name" {
  description = "Private DNS Zone name for Blob Storage Private Link"
  type        = string
  default     = "privatelink.blob.core.windows.net"
}
