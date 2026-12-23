output "resource_group_name" {
  description = "Spoke Resource Group Name"
  value       = azurerm_resource_group.spoke.name
}

output "vnet_id" {
  description = "Spoke Virtual Network ID"
  value       = azurerm_virtual_network.spoke.id
}

output "vnet_name" {
  description = "Spoke Virtual Network Name"
  value       = azurerm_virtual_network.spoke.name
}

output "appgw_subnet_id" {
  description = "Subnet ID for Application Gateway"
  value       = azurerm_subnet.appgw.id
}

output "web_subnet_id" {
  description = "Subnet ID for Web Tier"
  value       = azurerm_subnet.web.id
}

output "app_subnet_id" {
  description = "Subnet ID for App Tier"
  value       = azurerm_subnet.app.id
}

output "data_subnet_id" {
  description = "Subnet ID for Data Tier"
  value       = azurerm_subnet.data.id
}

output "private_endpoints_subnet_id" {
  description = "Subnet ID for Private Endpoints"
  value       = var.private_endpoints_subnet_prefix != "" ? azurerm_subnet.private_endpoints[0].id : null
}

output "asg_web_id" {
  description = "Application Security Group ID for Web Tier"
  value       = azurerm_application_security_group.asg_web.id
}

output "asg_app_id" {
  description = "Application Security Group ID for App Tier"
  value       = azurerm_application_security_group.asg_app.id
}

output "asg_data_id" {
  description = "Application Security Group ID for Data Tier"
  value       = azurerm_application_security_group.asg_data.id
}

output "internal_lb_backend_pool_id" {
  description = "Backend Address Pool ID of Internal App Load Balancer"
  value       = azurerm_lb_backend_address_pool.app_backend_pool.id
}

output "public_lb_backend_pool_id" {
  description = "Backend Address Pool ID of Public Load Balancer"
  value       = var.public_subnet_prefix != "" ? azurerm_lb_backend_address_pool.public_backend_pool[0].id : null
}

