# Azure Subscription & Tenant from Active Azure CLI Session
subscription_id = "6229b745-7150-4182-a6e3-946aa7cccdfe"
tenant_id       = "c6aefa55-260f-43b6-9c57-f27f423b0797"
location        = "eastus"

# Tags
tags = {
  Environment = "Production"
  Owner       = "Cloud-Architecture-Team"
  ManagedBy   = "Terraform"
  Project     = "Azure-Hub-Spoke"
}

# Hub Network Address Space (10.0.0.0/16)
hub_vnet_address_space       = ["10.0.0.0/16"]
hub_management_subnet_prefix = "10.0.0.0/24"
hub_firewall_subnet_prefix   = "10.0.1.0/26"
hub_gateway_subnet_prefix    = "10.0.2.0/24"
hub_bastion_subnet_prefix    = "10.0.3.0/26"

# Spoke Prod Address Space (10.1.0.0/16)
spoke_prod_vnet_address_space              = ["10.1.0.0/16"]
spoke_prod_appgw_subnet_prefix             = "10.1.0.0/24"
spoke_prod_public_subnet_prefix            = "10.1.1.0/24"
spoke_prod_web_subnet_prefix               = "10.1.2.0/24"
spoke_prod_app_subnet_prefix               = "10.1.3.0/24"
spoke_prod_data_subnet_prefix              = "10.1.4.0/24"
spoke_prod_private_endpoints_subnet_prefix = "10.1.5.0/24"

# Spoke Dev Address Space (10.2.0.0/16)
spoke_dev_vnet_address_space  = ["10.2.0.0/16"]
spoke_dev_appgw_subnet_prefix = "10.2.0.0/24"
spoke_dev_web_subnet_prefix   = "10.2.1.0/24"
spoke_dev_app_subnet_prefix   = "10.2.2.0/24"
spoke_dev_data_subnet_prefix  = "10.2.3.0/24"

# Hybrid Connectivity (On-Premises Datacenter)
onprem_gateway_ip     = "203.0.113.1"
onprem_address_spaces = ["192.168.0.0/16"]
vpn_shared_key        = "AzureCloudEnterpriseSecretKey2026!"

# Compute & Management Credentials
admin_username    = "azureadmin"
admin_password    = "P@ssw0rdAzure2026!"
vm_count_per_tier = 2

# Feature Flags
enable_bastion              = true
enable_vpn_gateway          = true
enable_expressroute_gateway = true
enable_defender_for_cloud   = true
enable_ddos_protection      = false

