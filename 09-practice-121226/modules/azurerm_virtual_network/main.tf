resource "azurerm_virtual_network" "this" {
  for_each = var.vnets

  name                = each.key
  location            = each.value.location
  resource_group_name = each.value.rg_name
  address_space       = each.value.address_space
}
