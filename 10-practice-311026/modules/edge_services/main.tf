resource "azurerm_resource_group" "edge" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Global DDoS Protection Plan
resource "azurerm_network_ddos_protection_plan" "ddos" {
  count               = var.enable_ddos_protection ? 1 : 0
  name                = "ddos-plan-global"
  location            = azurerm_resource_group.edge.location
  resource_group_name = azurerm_resource_group.edge.name
  tags                = var.tags
}

# Azure Front Door Profile (Edge / CDN / Global Anycast Load Balancer)
resource "azurerm_cdn_frontdoor_profile" "afd" {
  name                = var.frontdoor_profile_name
  resource_group_name = azurerm_resource_group.edge.name
  sku_name            = var.frontdoor_sku
  tags                = var.tags
}

# Front Door Endpoint
resource "azurerm_cdn_frontdoor_endpoint" "endpoint" {
  name                     = "fde-enterprise-app"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.afd.id
  tags                     = var.tags
}

# Edge Web Application Firewall (WAF) Policy
resource "azurerm_cdn_frontdoor_firewall_policy" "waf_policy" {
  name                              = "wafpolicyedge"
  resource_group_name               = azurerm_resource_group.edge.name
  sku_name                          = azurerm_cdn_frontdoor_profile.afd.sku_name
  enabled                           = true
  mode                              = "Prevention"
  custom_block_response_status_code = 403
  tags                              = var.tags

  managed_rule {
    type    = "DefaultRuleSet"
    version = "1.0"
    action  = "Block"
  }
}

# Associate Front Door WAF Security Policy to Endpoint
resource "azurerm_cdn_frontdoor_security_policy" "sec_policy" {
  name                     = "secpolicy-waf-association"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.afd.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.waf_policy.id

      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.endpoint.id
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}

# Front Door Origin Group (Spoke-Prod Backend)
resource "azurerm_cdn_frontdoor_origin_group" "origin_group" {
  name                     = "og-spoke-prod"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.afd.id

  load_balancing {
    additional_latency_in_milliseconds = 50
    sample_size                        = 4
    successful_samples_required        = 3
  }

  health_probe {
    path                = "/"
    protocol            = "Https"
    interval_in_seconds = 100
    request_type        = "HEAD"
  }
}

# Front Door Origin pointing to Spoke-Prod Application Gateway
resource "azurerm_cdn_frontdoor_origin" "prod_appgw_origin" {
  name                          = "origin-prod-appgw"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.origin_group.id
  enabled                       = true

  certificate_name_check_enabled = false
  host_name                      = var.backend_appgw_prod_fqdn
  http_port                      = 80
  https_port                     = 443
  origin_host_header             = var.backend_appgw_prod_fqdn
  priority                       = 1
  weight                         = 1000
}

# Front Door Routing Rule
resource "azurerm_cdn_frontdoor_route" "route" {
  name                          = "route-prod-traffic"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.endpoint.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.origin_group.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.prod_appgw_origin.id]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  link_to_default_domain = true
  https_redirect_enabled = true
}

