# ========================================================
# PARENT MODULE: Enterprise Azure Landing Zone
# ========================================================

# 1. Resource Groups
resource "azurerm_resource_group" "hub" {
  name     = "rg-hub-${var.prefix}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "spokes" {
  for_each = var.spokes
  name     = "${each.value.rg_name}-${var.prefix}"
  location = var.location
  tags = merge(var.tags, {
    Environment = upper(each.key)
  })
}

# 2. Child Module: Hub Network (Firewall, Bastion, Gateways)
module "hub" {
  source = "./modules/hub"

  resource_group_name           = azurerm_resource_group.hub.name
  location                      = var.location
  hub_vnet_name                 = "vnet-hub-${var.prefix}"
  hub_address_space             = var.hub_address_space
  firewall_subnet_prefix        = var.hub_subnets.firewall
  bastion_subnet_prefix         = var.hub_subnets.bastion
  gateway_subnet_prefix         = var.hub_subnets.gateway
  shared_services_subnet_prefix = var.hub_subnets.shared_services
  tags                          = var.tags
}

# 3. Child Module: Shared Services (Key Vault, ACR, Storage GRS, Monitoring)
module "shared_services" {
  source = "./modules/shared_services"

  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  prefix              = var.prefix
  tags                = var.tags
}

# 4. Child Module: Generic & Reusable Spoke Network (Prod, Dev, Test + Future Spokes)
module "spokes" {
  source   = "./modules/spoke"
  for_each = var.spokes

  spoke_name              = each.key
  resource_group_name     = azurerm_resource_group.spokes[each.key].name
  location                = var.location
  spoke_address_space     = each.value.address_space
  subnets                 = each.value.subnets
  hub_vnet_id             = module.hub.hub_vnet_id
  hub_vnet_name           = module.hub.hub_vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name
  firewall_private_ip     = module.hub.firewall_private_ip
  tags = merge(var.tags, {
    Environment = upper(each.key)
  })
}

# ========================================================
# 5. Child Module: Axion Systems 3-Tier Application Workload
# Deployed inside Production Spoke (10.1.0.0/16)
# ========================================================
module "axion_app" {
  source = "./modules/axion_app"

  resource_group_name = azurerm_resource_group.spokes["prod"].name
  location            = var.location
  prefix              = var.prefix
  agw_subnet_id       = module.spokes["prod"].agw_subnet_id
  web_subnet_id       = module.spokes["prod"].web_subnet_id
  app_subnet_id       = module.spokes["prod"].app_subnet_id
  data_subnet_id      = module.spokes["prod"].data_subnet_id
  key_vault_id        = module.shared_services.key_vault_id
  tags = merge(var.tags, {
    Application = "Axion-Petroleum-IoT"
    Environment = "PROD"
  })
}
