# ==============================================================================
# CONTOSO FINSECURE LANDING ZONE - AXION SYSTEMS AZURE ARCHITECTURE
# Terraform Parent-Child Module Architecture
# ==============================================================================

# ------------------------------------------------------------------------------
# Resource Groups
# ------------------------------------------------------------------------------
resource "azurerm_resource_group" "hub" {
  name     = "${var.prefix}-hub-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "shared" {
  name     = "${var.prefix}-shared-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "prod" {
  name     = "${var.prefix}-prod-spoke-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "isolated" {
  count    = var.deploy_isolated_spokes ? 1 : 0
  name     = "${var.prefix}-isolated-spokes-rg"
  location = var.location
  tags     = var.tags
}

# ------------------------------------------------------------------------------
# Module 1: Shared Services (Log Analytics, Key Vault, ACR, Storage GRS, Automation)
# ------------------------------------------------------------------------------
module "shared_services" {
  source              = "./modules/shared_services"
  resource_group_name = azurerm_resource_group.shared.name
  location            = var.location
  prefix              = var.prefix
  tags                = var.tags
}

# ------------------------------------------------------------------------------
# Module 2: Azure Hub VNet (Firewall, Bastion, Gateway Subnet, Peering Hub)
# ------------------------------------------------------------------------------
module "hub" {
  source                     = "./modules/hub"
  resource_group_name        = azurerm_resource_group.hub.name
  location                   = var.location
  prefix                     = var.prefix
  vnet_address_space         = var.hub_vnet_cidr
  firewall_subnet_cidr       = "10.0.1.0/24"
  bastion_subnet_cidr        = "10.0.2.0/24"
  gateway_subnet_cidr        = "10.0.3.0/24"
  shared_services_subnet_cidr= "10.0.4.0/24"
  enable_vpn_gateway         = var.enable_vpn_gateway
  log_analytics_workspace_id = module.shared_services.log_analytics_workspace_id
  tags                       = var.tags
}

# ------------------------------------------------------------------------------
# Module 3: Production Spoke Network (10.1.0.0/16)
# ------------------------------------------------------------------------------
module "spoke_prod" {
  source                  = "./modules/spoke"
  spoke_name              = "${var.prefix}-prod"
  resource_group_name     = azurerm_resource_group.prod.name
  location                = var.location
  vnet_cidr               = var.prod_spoke_vnet_cidr
  ingress_subnet_cidr     = "10.1.1.0/24"
  web_subnet_cidr         = "10.1.2.0/24"
  app_subnet_cidr         = "10.1.3.0/24"
  data_subnet_cidr        = "10.1.4.0/24"
  hub_vnet_id             = module.hub.hub_vnet_id
  hub_vnet_name           = module.hub.hub_vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  firewall_private_ip     = module.hub.firewall_private_ip
  bastion_subnet_cidr     = "10.0.2.0/24"
  tags                    = merge(var.tags, { Environment = "Production" })
}

# ------------------------------------------------------------------------------
# Module 4: Isolated Environments - Dev Spoke (10.2.0.0/16)
# ------------------------------------------------------------------------------
module "spoke_dev" {
  count                   = var.deploy_isolated_spokes ? 1 : 0
  source                  = "./modules/spoke"
  spoke_name              = "${var.prefix}-dev"
  resource_group_name     = azurerm_resource_group.isolated[0].name
  location                = var.location
  vnet_cidr               = var.dev_spoke_vnet_cidr
  ingress_subnet_cidr     = null
  web_subnet_cidr         = "10.2.2.0/24"
  app_subnet_cidr         = "10.2.3.0/24"
  data_subnet_cidr        = "10.2.4.0/24"
  hub_vnet_id             = module.hub.hub_vnet_id
  hub_vnet_name           = module.hub.hub_vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  firewall_private_ip     = module.hub.firewall_private_ip
  bastion_subnet_cidr     = "10.0.2.0/24"
  tags                    = merge(var.tags, { Environment = "Development" })
}

# ------------------------------------------------------------------------------
# Module 5: Isolated Environments - Test Spoke (10.3.0.0/16)
# ------------------------------------------------------------------------------
module "spoke_test" {
  count                   = var.deploy_isolated_spokes ? 1 : 0
  source                  = "./modules/spoke"
  spoke_name              = "${var.prefix}-test"
  resource_group_name     = azurerm_resource_group.isolated[0].name
  location                = var.location
  vnet_cidr               = var.test_spoke_vnet_cidr
  ingress_subnet_cidr     = null
  web_subnet_cidr         = "10.3.2.0/24"
  app_subnet_cidr         = "10.3.3.0/24"
  data_subnet_cidr        = "10.3.4.0/24"
  hub_vnet_id             = module.hub.hub_vnet_id
  hub_vnet_name           = module.hub.hub_vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  firewall_private_ip     = module.hub.firewall_private_ip
  bastion_subnet_cidr     = "10.0.2.0/24"
  tags                    = merge(var.tags, { Environment = "Testing" })
}

# ------------------------------------------------------------------------------
# Module 6: Axion Application (Tiers 1 to 5)
# ------------------------------------------------------------------------------
module "axion_app" {
  source              = "./modules/axion_app"
  resource_group_name = azurerm_resource_group.prod.name
  location            = var.location
  prefix              = var.prefix
  ingress_subnet_id   = module.spoke_prod.ingress_subnet_id
  web_subnet_id       = module.spoke_prod.web_subnet_id
  app_subnet_id       = module.spoke_prod.app_subnet_id
  data_subnet_id      = module.spoke_prod.data_subnet_id
  key_vault_id        = module.shared_services.key_vault_id
  vm_size             = var.vm_size
  admin_username      = var.admin_username
  tags                = var.tags
}

# ------------------------------------------------------------------------------
# Module 7: Governance & Azure Policy Guardrails
# ------------------------------------------------------------------------------
module "governance" {
  source    = "./modules/governance"
  scope_id  = azurerm_resource_group.prod.id
  prefix    = var.prefix
}
