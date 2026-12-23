output "resource_group_id" {
  description = "The ID of the created Resource Group"
  value       = azurerm_resource_group.rg.id
}

output "resource_group_name" {
  description = "The Name of the created Resource Group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_location" {
  description = "The location of the created Resource Group"
  value       = azurerm_resource_group.rg.location
}
