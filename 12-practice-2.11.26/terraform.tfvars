location            = "eastus"
resource_group_name = "rg-peering-privatelink-demo"

tags = {
  Environment = "Practice"
  Project     = "Azure-Private-Endpoint-Architecture"
  ManagedBy   = "Terraform"
}

# ==============================================================================
# Generic VNets & Subnets matching the architecture diagram:
# 1. Spoke VNet: 10.143.0.0/16 with VM Subnet: 10.143.0.0/24
# 2. Hub VNet:   10.124.0.0/16 with PE Subnet: 10.124.2.0/24
# ==============================================================================
vnets = {
  "spoke-vnet" = {
    address_space = ["10.143.0.0/16"]
    subnets = {
      "vm-subnet" = {
        address_prefixes = ["10.143.0.0/24"]
      }
    }
  }

  "hub-vnet" = {
    address_space = ["10.124.0.0/16"]
    subnets = {
      "pe-subnet" = {
        address_prefixes = ["10.124.2.0/24"]
      }
    }
  }
}

enable_vnet_peering = true

# ==============================================================================
# VM in Spoke VNet (10.143.0.0/24)
# ==============================================================================
vm_config = {
  name                 = "vm-client-01"
  vnet_key             = "spoke-vnet"
  subnet_key           = "vm-subnet"
  size                 = "Standard_D2s_v4"
  admin_username       = "azureuser"
  admin_password       = "AzureP@ssw0rd2026!" # Change to your preferred secure password
  admin_ssh_public_key = null                 # Or supply your ssh-rsa key string
  enable_public_ip     = true                 # Allows direct SSH login for testing nslookup/curl
  create_nsg           = true
  static_private_ip    = "10.143.0.4"
}

# ==============================================================================
# Storage Account (Must be globally unique, 3-24 lowercase alphanumeric chars)
# ==============================================================================
storage_config = {
  name                          = "distorage654321prac" # Globally unique name
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false # Disallow public internet access; strictly private
  containers                    = ["blob-container"]
}

# ==============================================================================
# Private Endpoint in Hub VNet PE Subnet (10.124.2.0/24) with Private IP 10.124.2.4
# ==============================================================================
private_endpoint_config = {
  name              = "pe-storage-blob"
  vnet_key          = "hub-vnet"
  subnet_key        = "pe-subnet"
  subresource_names = ["blob"]
  static_private_ip = "10.124.2.4"
}

# ==============================================================================
# Private DNS Zone for Storage Blob Private Link
# ==============================================================================
dns_zone_name = "privatelink.blob.core.windows.net"
