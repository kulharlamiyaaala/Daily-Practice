# Resource Group - The foundational container for all Landing Zone assets
resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    CreatedDate = "2026-11-04"
  }
}

# Module 1: Networking & Traffic Distribution
module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  project_name        = var.project_name
  environment         = var.environment
  vnet_cidr           = var.vnet_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  app_subnet_cidr     = var.app_subnet_cidr
  data_subnet_cidr    = var.data_subnet_cidr
}

# Module 2: Governance, Observability & FinOps
module "governance" {
  source                = "./modules/governance"
  resource_group_name   = azurerm_resource_group.rg.name
  resource_group_id     = azurerm_resource_group.rg.id
  location              = azurerm_resource_group.rg.location
  project_name          = var.project_name
  environment           = var.environment
  monthly_budget_amount = var.monthly_budget_amount
  alert_email           = var.alert_email
}

# Module 3: Storage & Databases (Cosmos DB + Azure SQL + Storage Accounts)
module "data" {
  source              = "./modules/data"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  project_name        = var.project_name
  environment         = var.environment
  data_subnet_id      = module.network.data_subnet_id
  admin_username      = var.admin_username
  admin_password      = var.admin_password
}

# Module 4: Compute & Serverless (App Service + Functions + Linux VM)
module "compute" {
  source                         = "./modules/compute"
  resource_group_name            = azurerm_resource_group.rg.name
  location                       = azurerm_resource_group.rg.location
  project_name                   = var.project_name
  environment                    = var.environment
  app_subnet_id                  = module.network.app_subnet_id
  storage_account_name           = module.data.storage_account_name
  storage_account_access_key     = module.data.storage_primary_access_key
  storage_connection_string      = module.data.storage_primary_connection_string
  app_insights_connection_string = module.governance.app_insights_connection_string
  cosmos_endpoint                = module.data.cosmos_endpoint
  cosmos_primary_key             = module.data.cosmos_primary_key
  sql_server_fqdn                = module.data.sql_server_fqdn
  sql_database_name              = module.data.sql_database_name
  admin_username                 = var.admin_username
  admin_password                 = var.admin_password
}

