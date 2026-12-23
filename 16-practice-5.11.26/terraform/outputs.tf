output "resource_group_name" {
  description = "The name of the Resource Group created"
  value       = azurerm_resource_group.rg.name
}

output "logic_app_name" {
  description = "The name of the Logic App workflow"
  value       = azurerm_logic_app_workflow.expiry_logic_app.name
}

output "managed_identity_id" {
  description = "Resource ID of the User-Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.scanner_identity.id
}

output "managed_identity_client_id" {
  description = "Client ID of the Managed Identity for Graph API verification"
  value       = azurerm_user_assigned_identity.scanner_identity.client_id
}

output "managed_identity_principal_id" {
  description = "Object ID of the Managed Identity"
  value       = azurerm_user_assigned_identity.scanner_identity.principal_id
}

output "key_vault_name" {
  description = "The name of the Key Vault storing secrets"
  value       = azurerm_key_vault.kv.name
}

output "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics Workspace for audit logs"
  value       = azurerm_log_analytics_workspace.law.id
}

