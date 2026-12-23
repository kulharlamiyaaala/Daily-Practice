output "appgw_id" {
  description = "Application Gateway Resource ID"
  value       = azurerm_application_gateway.appgw.id
}

output "appgw_public_ip" {
  description = "Application Gateway Frontend Public IP"
  value       = azurerm_public_ip.appgw_pip.ip_address
}

output "appgw_public_ip_fqdn" {
  description = "Application Gateway Frontend Public IP FQDN"
  value       = azurerm_public_ip.appgw_pip.fqdn
}

output "web_vm_private_ips" {
  description = "Private IPs of Web VMs"
  value       = [for nic in azurerm_network_interface.web_nic : nic.private_ip_address]
}

output "app_vm_private_ips" {
  description = "Private IPs of App VMs"
  value       = [for nic in azurerm_network_interface.app_nic : nic.private_ip_address]
}

output "data_vm_private_ips" {
  description = "Private IPs of Data VMs"
  value       = [for nic in azurerm_network_interface.data_nic : nic.private_ip_address]
}

output "storage_account_id" {
  description = "PaaS Storage Account ID"
  value       = var.deploy_paas_endpoints ? azurerm_storage_account.sa[0].id : null
}

output "sql_server_id" {
  description = "PaaS SQL Server ID"
  value       = var.deploy_paas_endpoints ? azurerm_mssql_server.sql_server[0].id : null
}

