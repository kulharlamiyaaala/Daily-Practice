output "app_gateway_public_ip" {
  description = "Tier 1 - Public HTTPS Entry Point for Internet Users & Petroleum Sensors"
  value       = module.axion_app.app_gateway_public_ip
}

output "azure_firewall_public_ip" {
  description = "Azure Hub Firewall Public IP"
  value       = module.hub.firewall_public_ip
}

output "azure_firewall_private_ip" {
  description = "Azure Hub Firewall Private IP for Spoke UDR egress routing"
  value       = module.hub.firewall_private_ip
}

output "azure_bastion_host_id" {
  description = "Azure Bastion Host ID for secure admin access to VMs without public IPs"
  value       = module.hub.bastion_host_id
}

output "log_analytics_workspace_id" {
  description = "Shared Services - Centralized Log Analytics Workspace ID"
  value       = module.shared_services.log_analytics_workspace_id
}

output "shared_key_vault_uri" {
  description = "Shared Services - Key Vault URI for Secrets & Access Control"
  value       = module.shared_services.key_vault_uri
}

output "acr_login_server" {
  description = "Shared Services - Azure Container Registry login server"
  value       = module.shared_services.acr_login_server
}

output "workload_private_ips" {
  description = "Private IP addresses for the isolated application tiers"
  value = {
    web_vm  = module.axion_app.web_vm_private_ip
    app_vm  = module.axion_app.app_vm_private_ip
    data_vm = module.axion_app.data_vm_private_ip
  }
}
