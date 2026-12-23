resource "azurerm_virtual_network_peering" "direction_1_to_2" {
  name                         = var.peering_name_1_to_2 != null ? var.peering_name_1_to_2 : "${var.vnet_1_name}-to-${var.vnet_2_name}"
  resource_group_name          = var.vnet_1_rg_name
  virtual_network_name         = var.vnet_1_name
  remote_virtual_network_id    = var.vnet_2_id
  allow_virtual_network_access = var.allow_virtual_network_access
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = var.allow_gateway_transit
  use_remote_gateways          = var.use_remote_gateways
}

resource "azurerm_virtual_network_peering" "direction_2_to_1" {
  name                         = var.peering_name_2_to_1 != null ? var.peering_name_2_to_1 : "${var.vnet_2_name}-to-${var.vnet_1_name}"
  resource_group_name          = var.vnet_2_rg_name
  virtual_network_name         = var.vnet_2_name
  remote_virtual_network_id    = var.vnet_1_id
  allow_virtual_network_access = var.allow_virtual_network_access
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = var.allow_gateway_transit
  use_remote_gateways          = false
}

