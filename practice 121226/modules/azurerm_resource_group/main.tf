resource "azurerm_resource_group" "this" {
  for_each = var.rgs

  name     = each.key
  location = each.value.location
}
