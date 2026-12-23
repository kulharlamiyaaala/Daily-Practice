output "resource_group_name" {
  description = "Shared Services Resource Group Name"
  value       = azurerm_resource_group.shared.name
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace Resource ID"
  value       = azurerm_log_analytics_workspace.central_logging.id
}

output "log_analytics_workspace_name" {
  description = "Central Log Analytics Workspace Name"
  value       = azurerm_log_analytics_workspace.central_logging.name
}

output "recovery_services_vault_id" {
  description = "Central Recovery Services Vault ID"
  value       = azurerm_recovery_services_vault.backup_vault.id
}

output "recovery_services_vault_name" {
  description = "Central Recovery Services Vault Name"
  value       = azurerm_recovery_services_vault.backup_vault.name
}

output "vm_backup_policy_id" {
  description = "Default VM Backup Policy ID"
  value       = azurerm_backup_policy_vm.daily_backup.id
}

output "automation_account_id" {
  description = "Automation Account ID"
  value       = azurerm_automation_account.update_management.id
}

output "key_vault_id" {
  description = "Central Key Vault ID"
  value       = azurerm_key_vault.central_vault.id
}

output "key_vault_uri" {
  description = "Central Key Vault URI"
  value       = azurerm_key_vault.central_vault.vault_uri
}

