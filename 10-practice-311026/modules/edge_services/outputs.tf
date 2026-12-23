output "frontdoor_profile_id" {
  description = "Front Door Profile ID"
  value       = azurerm_cdn_frontdoor_profile.afd.id
}

output "frontdoor_endpoint_hostname" {
  description = "Public Hostname of Azure Front Door endpoint"
  value       = azurerm_cdn_frontdoor_endpoint.endpoint.host_name
}

output "ddos_protection_plan_id" {
  description = "DDoS Protection Plan ID"
  value       = var.enable_ddos_protection ? azurerm_network_ddos_protection_plan.ddos[0].id : null
}

