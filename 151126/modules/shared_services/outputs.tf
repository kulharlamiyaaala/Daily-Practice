output "log_analytics_workspace_id" {
  value       = azurerm_log_analytics_workspace.law.id
  description = "ID of the Centralized Log Analytics Workspace"
}

output "log_analytics_workspace_name" {
  value       = azurerm_log_analytics_workspace.law.name
  description = "Name of the Log Analytics Workspace"
}

output "key_vault_id" {
  value       = azurerm_key_vault.kv.id
  description = "ID of the Shared Key Vault"
}

output "key_vault_name" {
  value       = azurerm_key_vault.kv.name
  description = "Name of the Shared Key Vault"
}

output "key_vault_uri" {
  value       = azurerm_key_vault.kv.vault_uri
  description = "URI of the Shared Key Vault"
}

output "acr_id" {
  value       = azurerm_container_registry.acr.id
  description = "ID of the Azure Container Registry"
}

output "acr_login_server" {
  value       = azurerm_container_registry.acr.login_server
  description = "Login server URL of the ACR"
}

output "storage_account_id" {
  value       = azurerm_storage_account.storage_grs.id
  description = "ID of the GRS Storage Account"
}

output "automation_account_id" {
  value       = azurerm_automation_account.automation.id
  description = "ID of the Azure Automation Account"
}
