output "vnet_id" {
  value       = azurerm_virtual_network.spoke.id
  description = "ID of the Spoke Virtual Network"
}

output "vnet_name" {
  value       = azurerm_virtual_network.spoke.name
  description = "Name of the Spoke Virtual Network"
}

output "ingress_subnet_id" {
  value       = length(azurerm_subnet.ingress) > 0 ? azurerm_subnet.ingress[0].id : null
  description = "Subnet ID for Tier 1 Ingress"
}

output "web_subnet_id" {
  value       = azurerm_subnet.web.id
  description = "Subnet ID for Tier 2 Web"
}

output "app_subnet_id" {
  value       = azurerm_subnet.app.id
  description = "Subnet ID for Tier 3 Application"
}

output "data_subnet_id" {
  value       = azurerm_subnet.data.id
  description = "Subnet ID for Tier 4 Data"
}
