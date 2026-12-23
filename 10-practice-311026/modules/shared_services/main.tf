resource "azurerm_resource_group" "shared" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Central Logging (Log Analytics Workspace)
resource "azurerm_log_analytics_workspace" "central_logging" {
  name                = var.log_analytics_workspace_name
  location            = azurerm_resource_group.shared.location
  resource_group_name = azurerm_resource_group.shared.name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_in_days
  tags                = var.tags
}

# Microsoft Sentinel (SIEM onboarding)
resource "azurerm_log_analytics_solution" "sentinel" {
  solution_name         = "SecurityInsights"
  location              = azurerm_resource_group.shared.location
  resource_group_name   = azurerm_resource_group.shared.name
  workspace_resource_id = azurerm_log_analytics_workspace.central_logging.id
  workspace_name        = azurerm_log_analytics_workspace.central_logging.name

  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/SecurityInsights"
  }
}

# Central Recovery Services / Backup Vault
resource "azurerm_recovery_services_vault" "backup_vault" {
  name                = var.recovery_services_vault_name
  location            = azurerm_resource_group.shared.location
  resource_group_name = azurerm_resource_group.shared.name
  sku                 = "Standard"
  tags                = var.tags
}

# Central VM Backup Policy
resource "azurerm_backup_policy_vm" "daily_backup" {
  name                = "policy-daily-vm-backup"
  resource_group_name = azurerm_resource_group.shared.name
  recovery_vault_name = azurerm_recovery_services_vault.backup_vault.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = 30
  }
}

# Update Management / Azure Automation Account
resource "azurerm_automation_account" "update_management" {
  name                = var.automation_account_name
  location            = azurerm_resource_group.shared.location
  resource_group_name = azurerm_resource_group.shared.name
  sku_name            = "Basic"
  tags                = var.tags
}

# Central Azure Key Vault
resource "azurerm_key_vault" "central_vault" {
  name                        = var.key_vault_name
  location                    = azurerm_resource_group.shared.location
  resource_group_name         = azurerm_resource_group.shared.name
  enabled_for_disk_encryption = true
  tenant_id                   = var.tenant_id
  soft_delete_retention_days  = 90
  purge_protection_enabled    = false
  sku_name                    = "standard"
  rbac_authorization_enabled  = true
  tags                        = var.tags

  network_acls {
    bypass         = "AzureServices"
    default_action = "Allow" # In locked-down production, change to Deny when Private Link is fully routed
  }
}

