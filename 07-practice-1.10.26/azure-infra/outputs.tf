# ============================================================
# Outputs
# ============================================================

output "resource_group_name" {
  description = "Resource group name"
  value       = azurerm_resource_group.main.name
}

output "vnet_name" {
  description = "Virtual network name"
  value       = azurerm_virtual_network.main.name
}

output "public_ip_address" {
  description = "Public IP address of the frontend load balancer"
  value       = azurerm_public_ip.lb.ip_address
}

output "dns_zone_name_servers" {
  description = "DNS Zone name servers — point your domain registrar here"
  value       = azurerm_dns_zone.main.name_servers
}

output "frontend_lb_id" {
  description = "Frontend (external) Load Balancer ID"
  value       = azurerm_lb.frontend.id
}

output "backend_lb_private_ip" {
  description = "Internal backend Load Balancer private IP"
  value       = azurerm_lb.backend.frontend_ip_configuration[0].private_ip_address
}

output "frontend_vm_names" {
  description = "Names of the frontend VMs"
  value       = azurerm_linux_virtual_machine.frontend[*].name
}

output "backend_vm_names" {
  description = "Names of the backend VMs"
  value       = azurerm_linux_virtual_machine.backend[*].name
}

output "postgresql_fqdn" {
  description = "PostgreSQL Flexible Server FQDN"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "bastion_host_name" {
  description = "Azure Bastion host name"
  value       = azurerm_bastion_host.main.name
}

output "bastion_public_ip" {
  description = "Azure Bastion public IP"
  value       = azurerm_public_ip.bastion.ip_address
}

