resource "random_string" "kv_suffix" {
  length  = 5
  special = false
  upper   = false
}

# ==============================================================================
# 1. Shared Services (Central Logging, Sentinel, Backup, Update Mgmt, Key Vault)
# ==============================================================================
module "shared_services" {
  source                       = "./modules/shared_services"
  resource_group_name          = "rg-shared-services"
  location                     = var.location
  tags                         = var.tags
  tenant_id                    = var.tenant_id
  key_vault_name               = "kv-central-${random_string.kv_suffix.result}"
  log_analytics_workspace_name = "law-central-shared"
}

# ==============================================================================
# 2. Hub Networking (Azure Firewall, Bastion, S2S VPN, ExpressRoute, Jumpbox, DNS)
# ==============================================================================
module "hub_networking" {
  source                      = "./modules/hub_networking"
  resource_group_name         = "rg-hub-networking"
  location                    = var.location
  tags                        = var.tags
  hub_vnet_name               = "vnet-hub-core"
  hub_address_space           = var.hub_vnet_address_space
  management_subnet_prefix    = var.hub_management_subnet_prefix
  firewall_subnet_prefix      = var.hub_firewall_subnet_prefix
  gateway_subnet_prefix       = var.hub_gateway_subnet_prefix
  bastion_subnet_prefix       = var.hub_bastion_subnet_prefix
  enable_bastion              = var.enable_bastion
  enable_vpn_gateway          = var.enable_vpn_gateway
  enable_expressroute_gateway = var.enable_expressroute_gateway
  onprem_gateway_ip           = var.onprem_gateway_ip
  onprem_address_spaces       = var.onprem_address_spaces
  vpn_shared_key              = var.vpn_shared_key
  admin_username              = var.admin_username
  admin_password              = var.admin_password
  log_analytics_workspace_id  = module.shared_services.log_analytics_workspace_id
}

# ==============================================================================
# 3. Spoke Prod Networking (10.1.0.0/16, ASGs, NSGs, UDRs, Peerings, ILB, Pub LB)
# ==============================================================================
module "spoke_prod_networking" {
  source                          = "./modules/spoke_networking"
  environment                     = "prod"
  resource_group_name             = "rg-spoke-prod-networking"
  location                        = var.location
  tags                            = var.tags
  vnet_address_space              = var.spoke_prod_vnet_address_space
  appgw_subnet_prefix             = var.spoke_prod_appgw_subnet_prefix
  public_subnet_prefix            = var.spoke_prod_public_subnet_prefix
  web_subnet_prefix               = var.spoke_prod_web_subnet_prefix
  app_subnet_prefix               = var.spoke_prod_app_subnet_prefix
  data_subnet_prefix              = var.spoke_prod_data_subnet_prefix
  private_endpoints_subnet_prefix = var.spoke_prod_private_endpoints_subnet_prefix
  hub_vnet_id                     = module.hub_networking.hub_vnet_id
  hub_vnet_name                   = module.hub_networking.hub_vnet_name
  hub_resource_group_name         = module.hub_networking.resource_group_name
  firewall_private_ip             = module.hub_networking.firewall_private_ip
  private_dns_zone_names          = module.hub_networking.private_dns_zone_names
}

# ==============================================================================
# 4. Spoke Dev Networking (10.2.0.0/16, ASGs, NSGs, UDRs, Peerings, ILB)
# ==============================================================================
module "spoke_dev_networking" {
  source                  = "./modules/spoke_networking"
  environment             = "dev"
  resource_group_name     = "rg-spoke-dev-networking"
  location                = var.location
  tags                    = var.tags
  vnet_address_space      = var.spoke_dev_vnet_address_space
  appgw_subnet_prefix     = var.spoke_dev_appgw_subnet_prefix
  public_subnet_prefix    = ""
  web_subnet_prefix       = var.spoke_dev_web_subnet_prefix
  app_subnet_prefix       = var.spoke_dev_app_subnet_prefix
  data_subnet_prefix      = var.spoke_dev_data_subnet_prefix
  hub_vnet_id             = module.hub_networking.hub_vnet_id
  hub_vnet_name           = module.hub_networking.hub_vnet_name
  hub_resource_group_name = module.hub_networking.resource_group_name
  firewall_private_ip     = module.hub_networking.firewall_private_ip
  private_dns_zone_names  = module.hub_networking.private_dns_zone_names
}

# ==============================================================================
# 5. Spoke Prod Workloads & PaaS (AppGW+WAF, VMs, Private Endpoints for PaaS)
# ==============================================================================
module "spoke_prod_workloads" {
  source                      = "./modules/workloads_and_paas"
  environment                 = "prod"
  resource_group_name         = "rg-spoke-prod-workloads"
  location                    = var.location
  tags                        = var.tags
  appgw_subnet_id             = module.spoke_prod_networking.appgw_subnet_id
  web_subnet_id               = module.spoke_prod_networking.web_subnet_id
  app_subnet_id               = module.spoke_prod_networking.app_subnet_id
  data_subnet_id              = module.spoke_prod_networking.data_subnet_id
  private_endpoints_subnet_id = module.spoke_prod_networking.private_endpoints_subnet_id
  asg_web_id                  = module.spoke_prod_networking.asg_web_id
  asg_app_id                  = module.spoke_prod_networking.asg_app_id
  asg_data_id                 = module.spoke_prod_networking.asg_data_id
  internal_lb_backend_pool_id = module.spoke_prod_networking.internal_lb_backend_pool_id
  admin_username              = var.admin_username
  admin_password              = var.admin_password
  vm_count_per_tier           = var.vm_count_per_tier
  deploy_paas_endpoints       = true
  key_vault_id                = module.shared_services.key_vault_id
  private_dns_zone_ids        = module.hub_networking.private_dns_zone_ids
}

# ==============================================================================
# 6. Spoke Dev Workloads (AppGW+WAF, Dev VMs)
# ==============================================================================
module "spoke_dev_workloads" {
  source                      = "./modules/workloads_and_paas"
  environment                 = "dev"
  resource_group_name         = "rg-spoke-dev-workloads"
  location                    = var.location
  tags                        = var.tags
  appgw_subnet_id             = module.spoke_dev_networking.appgw_subnet_id
  web_subnet_id               = module.spoke_dev_networking.web_subnet_id
  app_subnet_id               = module.spoke_dev_networking.app_subnet_id
  data_subnet_id              = module.spoke_dev_networking.data_subnet_id
  asg_web_id                  = module.spoke_dev_networking.asg_web_id
  asg_app_id                  = module.spoke_dev_networking.asg_app_id
  asg_data_id                 = module.spoke_dev_networking.asg_data_id
  internal_lb_backend_pool_id = module.spoke_dev_networking.internal_lb_backend_pool_id
  admin_username              = var.admin_username
  admin_password              = var.admin_password
  vm_count_per_tier           = 1
  deploy_paas_endpoints       = false
}

# ==============================================================================
# 7. Azure Edge Services (Front Door, CDN, Edge WAF, Anycast Load Balancing)
# ==============================================================================
module "edge_services" {
  source                  = "./modules/edge_services"
  resource_group_name     = "rg-edge-services"
  location                = var.location
  tags                    = var.tags
  backend_appgw_prod_fqdn = module.spoke_prod_workloads.appgw_public_ip
  enable_ddos_protection  = var.enable_ddos_protection
}

# ==============================================================================
# 8. Security & Governance (Defender for Cloud, Policies, Compliance)
# ==============================================================================
module "security_governance" {
  source                     = "./modules/security_governance"
  subscription_id            = var.subscription_id
  log_analytics_workspace_id = module.shared_services.log_analytics_workspace_id
  enable_defender_for_cloud  = var.enable_defender_for_cloud
}

