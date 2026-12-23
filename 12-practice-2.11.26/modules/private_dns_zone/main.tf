resource "azurerm_private_dns_zone" "this" {
  name                = var.zone_name
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "links" {
  for_each = var.vnet_links

  name                  = each.key
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this.name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = lookup(each.value, "registration_enabled", false)
  tags                  = var.tags
}

resource "azurerm_private_dns_a_record" "records" {
  for_each = var.a_records

  name                = each.key
  zone_name           = azurerm_private_dns_zone.this.name
  resource_group_name = var.resource_group_name
  ttl                 = lookup(each.value, "ttl", 300)
  records             = each.value.records
  tags                = var.tags
}

output "zone_id" {
  value = azurerm_private_dns_zone.this.id
}
