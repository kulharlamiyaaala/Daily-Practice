output "root_management_group_id" {
  description = "ID of the root management group"
  value       = azurerm_management_group.alz_root.id
}

output "platform_connectivity_mg_id" {
  description = "Management group ID for Connectivity subscriptions"
  value       = azurerm_management_group.platform_connectivity.id
}

output "platform_management_mg_id" {
  description = "Management group ID for Management subscriptions"
  value       = azurerm_management_group.platform_management.id
}

output "lz_prod_mg_id" {
  description = "Management group ID for Production workloads"
  value       = azurerm_management_group.lz_prod.id
}
