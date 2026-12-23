output "resource_group_name" {
  description = "Hub Resource Group Name"
  value       = azurerm_resource_group.hub.name
}

output "hub_vnet_id" {
  description = "Hub Virtual Network Resource ID"
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Hub Virtual Network Name"
  value       = azurerm_virtual_network.hub.name
}

output "firewall_private_ip" {
  description = "Azure Firewall Private IP address for next-hop routing"
  value       = azurerm_firewall.hub_firewall.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  description = "Azure Firewall Public IP address"
  value       = azurerm_public_ip.firewall.ip_address
}

output "firewall_id" {
  description = "Azure Firewall ID"
  value       = azurerm_firewall.hub_firewall.id
}

output "gateway_subnet_id" {
  description = "Hub Gateway Subnet ID"
  value       = azurerm_subnet.gateway.id
}

output "private_dns_zone_ids" {
  description = "Map of created Azure Private DNS zone IDs"
  value       = { for k, v in azurerm_private_dns_zone.zones : k => v.id }
}

output "private_dns_zone_names" {
  description = "Map of created Azure Private DNS zone names"
  value       = { for k, v in azurerm_private_dns_zone.zones : k => v.name }
}

output "bastion_host_id" {
  description = "Azure Bastion Host ID"
  value       = var.enable_bastion ? azurerm_bastion_host.bastion[0].id : null
}

output "vpn_gateway_id" {
  description = "VPN Gateway ID"
  value       = var.enable_vpn_gateway ? azurerm_virtual_network_gateway.vpn_gateway[0].id : null
}

output "jumpbox_private_ip" {
  description = "Internal Private IP of Jump Box"
  value       = azurerm_network_interface.jumpbox_nic.private_ip_address
}

