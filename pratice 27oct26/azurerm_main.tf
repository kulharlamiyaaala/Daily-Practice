resource "azurerm_resource_group" "rg43" {
  name     = "deven12"
  location = "westus"
}
resource "azurerm_resource_group" "rg454" {
  name     = "deven13"
  location = "westus"
}
resource "azurerm_resource_group" "rg265" {
  name     = "deven342"
  location = "westus"
}
resource "azurerm_resource_group" "rg236" {
  name     = "deven4454"
  location = "westus"
}
resource "azurerm_resource_group" "rg267" {
  name     = "deven5"
  location = "westus"
}
resource "azurerm_resource_group" "rg1228" {
  name     = "deven6"
  location = "westus"
}

resource "azurerm_storage_account" "storage" {
  for_each = {
    rg43   = azurerm_resource_group.rg43.name
    rg454  = azurerm_resource_group.rg454.name
    rg265  = azurerm_resource_group.rg265.name
    rg236  = azurerm_resource_group.rg236.name
    rg267  = azurerm_resource_group.rg267.name
    rg1228 = azurerm_resource_group.rg1228.name
  }

  name                     = "st${substr(md5(each.value), 0, 20)}"
  resource_group_name      = each.value
  location                 = "westus"
  account_tier             = "Standard"
  account_replication_type = "GRS"
}

