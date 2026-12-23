output "app_gateway_public_ip" {
  value       = azurerm_public_ip.appgw_pip.ip_address
  description = "Public IP of Tier 1 Application Gateway WAF (HTTPS Entry Point)"
}

output "web_vm_private_ip" {
  value       = azurerm_network_interface.web_nic.private_ip_address
  description = "Private IP of Tier 2 Web VM"
}

output "app_vm_private_ip" {
  value       = azurerm_network_interface.app_nic.private_ip_address
  description = "Private IP of Tier 3 FastAPI VM"
}

output "data_vm_private_ip" {
  value       = azurerm_network_interface.data_nic.private_ip_address
  description = "Private IP of Tier 4 PostgreSQL VM"
}

output "managed_identity_id" {
  value       = azurerm_user_assigned_identity.axion_identity.id
  description = "ID of the User Assigned Managed Identity (Tier 5 Security)"
}

output "managed_identity_client_id" {
  value       = azurerm_user_assigned_identity.axion_identity.client_id
  description = "Client ID of the User Assigned Managed Identity"
}

output "ssh_private_key_secret_id" {
  value       = azurerm_key_vault_secret.ssh_private_key.id
  description = "Key Vault Secret ID for the generated VM SSH Private Key"
}
