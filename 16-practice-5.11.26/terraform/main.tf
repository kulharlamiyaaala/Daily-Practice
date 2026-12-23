terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id != "" ? var.subscription_id : null
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
}

provider "azuread" {}

# -------------------------------------------------------------------------------------------------
# 1. Resource Group
# -------------------------------------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = "rg-appmon-${var.environment}-100"
  location = var.location
  tags     = var.tags
}

# -------------------------------------------------------------------------------------------------
# 2. Log Analytics Workspace
# -------------------------------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-appmon-${var.environment}-100"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

# -------------------------------------------------------------------------------------------------
# 3. User-Assigned Managed Identity
# -------------------------------------------------------------------------------------------------
resource "azurerm_user_assigned_identity" "scanner_identity" {
  name                = "id-appmon-${var.environment}-scanner"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

# -------------------------------------------------------------------------------------------------
# 4. Microsoft Graph Permissions Assignment (Application.Read.All)
# -------------------------------------------------------------------------------------------------
data "azuread_service_principal" "msgraph" {
  client_id = "00000003-0000-0000-c000-000000000000" # Microsoft Graph Service Principal
}

resource "azuread_app_role_assignment" "graph_app_read_all" {
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Application.Read.All"]
  principal_object_id = azurerm_user_assigned_identity.scanner_identity.principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

# -------------------------------------------------------------------------------------------------
# 5. Azure Key Vault & Secret Storage
# -------------------------------------------------------------------------------------------------
data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "kv" {
  name                        = "kv-appmon-${var.environment}-100"
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  enable_rbac_authorization   = true
  soft_delete_retention_days  = 90
  purge_protection_enabled    = true
  tags                        = var.tags
}

# Current operator/deployer permissions
resource "azurerm_role_assignment" "deployer_kv_admin" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Managed Identity read permissions
resource "azurerm_role_assignment" "identity_kv_user" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.scanner_identity.principal_id
}

# Secrets
resource "azurerm_key_vault_secret" "snow_url" {
  name         = "ServiceNow-InstanceUrl"
  value        = var.servicenow_instance_url
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [azurerm_role_assignment.deployer_kv_admin]
}

resource "azurerm_key_vault_secret" "snow_auth" {
  name         = "ServiceNow-AuthToken"
  value        = var.servicenow_auth_token
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [azurerm_role_assignment.deployer_kv_admin]
}

resource "azurerm_key_vault_secret" "teams_webhook" {
  name         = "Teams-WebhookUrl"
  value        = var.teams_webhook_url
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [azurerm_role_assignment.deployer_kv_admin]
}

# -------------------------------------------------------------------------------------------------
# 6. Logic App Resource
# -------------------------------------------------------------------------------------------------
resource "azurerm_logic_app_workflow" "expiry_logic_app" {
  name                = "la-appmon-${var.environment}-100"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.scanner_identity.id]
  }

  tags = var.tags
}

# -------------------------------------------------------------------------------------------------
# 7. Workflow Definition Deployment (Template Deployment)
# -------------------------------------------------------------------------------------------------
resource "azurerm_resource_group_template_deployment" "logic_app_workflow" {
  name                = "deploy-logic-app-workflow"
  resource_group_name = azurerm_resource_group.rg.name
  deployment_mode     = "Incremental"

  parameters_content = jsonencode({
    "logicAppName" = {
      value = azurerm_logic_app_workflow.expiry_logic_app.name
    }
    "keyVaultName" = {
      value = azurerm_key_vault.kv.name
    }
    "managedIdentityId" = {
      value = azurerm_user_assigned_identity.scanner_identity.id
    }
    "teamsWebhookUrl" = {
      value = var.teams_webhook_url
    }
    "alertEmailDL" = {
      value = var.alert_email_dl
    }
    "batchSize" = {
      value = var.batch_size
    }
  })

  template_content = file("${path.module}/../logic-app/workflow.json")

  depends_on = [
    azurerm_logic_app_workflow.expiry_logic_app,
    azuread_app_role_assignment.graph_app_read_all,
    azurerm_key_vault_secret.snow_auth,
    azurerm_key_vault_secret.teams_webhook
  ]
}

# -------------------------------------------------------------------------------------------------
# 8. Diagnostic Settings to Log Analytics
# -------------------------------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "logic_app_diag" {
  name                       = "diag-logicapp-to-law"
  target_resource_id         = azurerm_logic_app_workflow.expiry_logic_app.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log {
    category = "WorkflowRuntime"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

