output "tfstate_resource_group_name" {
  description = "Resource Group where Terraform remote state is stored"
  value       = azurerm_resource_group.tfstate_rg.name
}

output "tfstate_storage_account_name" {
  description = "Storage Account name for the Terraform backend configuration"
  value       = azurerm_storage_account.tfstate_sa.name
}

output "tfstate_container_name" {
  description = "Blob container name for tfstate"
  value       = azurerm_storage_container.tfstate_container.name
}
