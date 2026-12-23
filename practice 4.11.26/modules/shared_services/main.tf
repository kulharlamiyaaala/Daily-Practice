data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. Log Analytics Workspace (Central Monitoring & Observability)
resource "azurerm_log_analytics_workspace" "central" {
  name                = "log-${var.prefix}-central"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 90
  tags                = var.tags
}

# 2. Azure Key Vault (Secrets, Certs, Encryption Keys)
resource "azurerm_key_vault" "shared" {
  name                       = "kv-${var.prefix}-${random_string.suffix.result}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 90
  purge_protection_enabled   = false
  enable_rbac_authorization  = true
  tags                       = var.tags
}

# 3. Storage Account (Audit Logs & Diagnostic Data - Geo Redundant)
resource "azurerm_storage_account" "shared" {
  name                     = "st${var.prefix}${random_string.suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  min_tls_version          = "TLS1_2"

  tags = var.tags
}

# 4. Azure Container Registry (Central Golden Images)
resource "azurerm_container_registry" "shared" {
  name                = "acr${var.prefix}${random_string.suffix.result}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  admin_enabled       = false

  tags = var.tags
}

# 5. Azure Automation Account (Commented out: Azure allows only 1 Automation Account per subscription per region)
# resource "azurerm_automation_account" "shared" {
#   name                = "aa-${var.prefix}-shared"
#   location            = var.location
#   resource_group_name = var.resource_group_name
#   sku_name            = "Basic"
#   tags                = var.tags
# }


# Key Vault ID output for Application Secrets (Defined inline in main.tf - No output.tf used)
output "key_vault_id" {
  value = azurerm_key_vault.shared.id
}
