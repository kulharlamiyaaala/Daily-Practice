output "resource_group_name" {
  description = "The deployed Azure Resource Group"
  value       = azurerm_resource_group.rg.name
}

output "web_app_url" {
  description = "Live HTTPS endpoint for customer-facing Web App"
  value       = "https://${module.compute.web_app_default_hostname}"
}

output "function_app_url" {
  description = "Live HTTPS endpoint for Serverless Function App"
  value       = "https://${module.compute.function_app_default_hostname}"
}

output "load_balancer_ip" {
  description = "Public IP address of the Azure Load Balancer"
  value       = module.network.load_balancer_ip
}

output "sql_server_fqdn" {
  description = "Fully Qualified Domain Name of Azure SQL Server"
  value       = module.data.sql_server_fqdn
}

output "cosmos_endpoint" {
  description = "Endpoint of Azure Cosmos DB Account"
  value       = module.data.cosmos_endpoint
}

output "storage_account_name" {
  description = "Azure Storage Account for Blobs and Queues"
  value       = module.data.storage_account_name
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace Resource ID"
  value       = module.governance.log_analytics_workspace_id
}

