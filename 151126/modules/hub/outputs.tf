output "hub_vnet_id" {
  value       = azurerm_virtual_network.hub.id
  description = "ID of the Hub Virtual Network"
}

output "hub_vnet_name" {
  value       = azurerm_virtual_network.hub.name
  description = "Name of the Hub Virtual Network"
}

output "firewall_private_ip" {
  value       = azurerm_firewall.hub_fw.ip_configuration[0].private_ip_address
  description = "Private IP of Azure Firewall for UDR routing"
}

output "firewall_public_ip" {
  value       = azurerm_public_ip.firewall_pip.ip_address
  description = "Public IP of Azure Firewall"
}

output "firewall_id" {
  value       = azurerm_firewall.hub_fw.id
  description = "ID of Azure Firewall"
}

output "bastion_host_id" {
  value       = azurerm_bastion_host.bastion.id
  description = "ID of Azure Bastion"
}

output "bastion_subnet_id" {
  value       = azurerm_subnet.bastion.id
  description = "Subnet ID of Azure Bastion"
}

output "shared_services_subnet_id" {
  value       = azurerm_subnet.shared.id
  description = "Subnet ID of Hub Shared Services"
}
