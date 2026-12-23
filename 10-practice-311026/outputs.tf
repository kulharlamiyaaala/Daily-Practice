# ==============================================================================
# Edge & User Entry Points
# ==============================================================================

output "azure_frontdoor_url" {
  description = "Global Front Door URL for user entry (Edge Services with WAF & CDN)"
  value       = "https://${module.edge_services.frontdoor_endpoint_hostname}"
}

output "spoke_prod_application_gateway_ip" {
  description = "Prod Spoke Application Gateway Public IP"
  value       = module.spoke_prod_workloads.appgw_public_ip
}

output "spoke_dev_application_gateway_ip" {
  description = "Dev Spoke Application Gateway Public IP"
  value       = module.spoke_dev_workloads.appgw_public_ip
}

# ==============================================================================
# Hub & Routing Outputs
# ==============================================================================

output "hub_vnet_id" {
  description = "Hub Virtual Network Resource ID"
  value       = module.hub_networking.hub_vnet_id
}

output "azure_firewall_private_ip" {
  description = "Azure Firewall Private IP (Central inspection next-hop for UDRs)"
  value       = module.hub_networking.firewall_private_ip
}

output "azure_firewall_public_ip" {
  description = "Azure Firewall Egress Public IP"
  value       = module.hub_networking.firewall_public_ip
}

output "jumpbox_private_ip" {
  description = "Internal Private IP of Management Jump Box"
  value       = module.hub_networking.jumpbox_private_ip
}

# ==============================================================================
# Hybrid Connectivity
# ==============================================================================

output "vpn_gateway_id" {
  description = "Site-to-Site Virtual Network Gateway ID"
  value       = module.hub_networking.vpn_gateway_id
}

# ==============================================================================
# Shared Services & Management
# ==============================================================================

output "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace (Sentinel SIEM) ID"
  value       = module.shared_services.log_analytics_workspace_id
}

output "central_key_vault_uri" {
  description = "Central Azure Key Vault URI"
  value       = module.shared_services.key_vault_uri
}

output "recovery_services_vault_name" {
  description = "Central Recovery Services Vault Name"
  value       = module.shared_services.recovery_services_vault_name
}

