# Top-level Root Management Group for the Enterprise
resource "azurerm_management_group" "alz_root" {
  display_name = var.root_mg_display_name
  name         = var.root_mg_name
}

# --- 1. Platform Management Group ---
resource "azurerm_management_group" "platform" {
  display_name               = "Platform"
  name                       = "${var.root_mg_name}-platform"
  parent_management_group_id = azurerm_management_group.alz_root.id
}

resource "azurerm_management_group" "platform_management" {
  display_name               = "Management"
  name                       = "${var.root_mg_name}-platform-mgmt"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "platform_connectivity" {
  display_name               = "Connectivity"
  name                       = "${var.root_mg_name}-platform-conn"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "platform_identity" {
  display_name               = "Identity"
  name                       = "${var.root_mg_name}-platform-ident"
  parent_management_group_id = azurerm_management_group.platform.id
}

# --- 2. Landing Zones (Workloads) Management Group ---
resource "azurerm_management_group" "landing_zones" {
  display_name               = "Landing Zones"
  name                       = "${var.root_mg_name}-landingzones"
  parent_management_group_id = azurerm_management_group.alz_root.id
}

resource "azurerm_management_group" "lz_prod" {
  display_name               = "Corp-Prod"
  name                       = "${var.root_mg_name}-lz-prod"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "lz_nonprod" {
  display_name               = "Corp-NonProd"
  name                       = "${var.root_mg_name}-lz-nonprod"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

# --- 3. Sandbox Management Group ---
resource "azurerm_management_group" "sandboxes" {
  display_name               = "Sandboxes"
  name                       = "${var.root_mg_name}-sandboxes"
  parent_management_group_id = azurerm_management_group.alz_root.id
}

# --- Governance Policy: Allowed Locations Definition & Assignment ---
data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "mg-policy-allowed-locations"
  management_group_id  = azurerm_management_group.alz_root.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  description          = "Enforce deployment to approved regions across all enterprise subscriptions."
  display_name         = "Enterprise - Allowed Regions"

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}
