resource "azurerm_storage_account" "sa" {
  for_each = var.storage_accounts

  name                     = each.value.name
  resource_group_name      = each.value.resource_group_name
  location                 = each.value.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "container" {
  for_each = var.storage_accounts

  name                  = each.value.container_name
  storage_account_id    = azurerm_storage_account.sa[each.key].id
  container_access_type = "private"
}
