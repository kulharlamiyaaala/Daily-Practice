resource "azurerm_private_endpoint" "this" {
  name                = var.private_endpoint_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = var.service_connection_name != null ? var.service_connection_name : "${var.private_endpoint_name}-psc"
    private_connection_resource_id = var.target_resource_id
    is_manual_connection           = var.is_manual_connection
    subresource_names              = var.subresource_names
  }

  dynamic "private_dns_zone_group" {
    for_each = var.private_dns_zone_ids != null && length(var.private_dns_zone_ids) > 0 ? [1] : []
    content {
      name                 = var.private_dns_zone_group_name
      private_dns_zone_ids = var.private_dns_zone_ids
    }
  }

  dynamic "ip_configuration" {
    for_each = var.static_private_ip != null ? [1] : []
    content {
      name               = "static-ip-config"
      private_ip_address = var.static_private_ip
      subresource_name   = var.subresource_names[0]
      member_name        = var.subresource_names[0]
    }
  }

  tags = var.tags
}

