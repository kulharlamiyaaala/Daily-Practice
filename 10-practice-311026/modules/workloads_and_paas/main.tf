# ==============================================================================
# Application Gateway + WAF
# ==============================================================================

resource "azurerm_public_ip" "appgw_pip" {
  name                = "pip-appgw-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_web_application_firewall_policy" "appgw_waf_policy" {
  name                = "wafpol-appgw-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    max_request_body_size_in_kb = 128
    file_upload_limit_in_mb     = 100
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }
}

locals {
  appgw_gateway_ip_config_name  = "appgw-ip-config"
  appgw_frontend_ip_config_name = "appgw-frontend-ip"
  appgw_frontend_port_http      = "appgw-frontend-port-http"
  appgw_backend_pool_web        = "appgw-backend-pool-web"
  appgw_http_setting            = "appgw-http-setting"
  appgw_listener_http           = "appgw-listener-http"
  appgw_routing_rule            = "appgw-routing-rule"
}

resource "azurerm_application_gateway" "appgw" {
  name                = "agw-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
  firewall_policy_id  = azurerm_web_application_firewall_policy.appgw_waf_policy.id

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 2
    max_capacity = 5
  }

  gateway_ip_configuration {
    name      = local.appgw_gateway_ip_config_name
    subnet_id = var.appgw_subnet_id
  }

  frontend_port {
    name = local.appgw_frontend_port_http
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.appgw_frontend_ip_config_name
    public_ip_address_id = azurerm_public_ip.appgw_pip.id
  }

  backend_address_pool {
    name         = local.appgw_backend_pool_web
    ip_addresses = [for nic in azurerm_network_interface.web_nic : nic.private_ip_address]
  }

  backend_http_settings {
    name                  = local.appgw_http_setting
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = local.appgw_listener_http
    frontend_ip_configuration_name = local.appgw_frontend_ip_config_name
    frontend_port_name             = local.appgw_frontend_port_http
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.appgw_routing_rule
    rule_type                  = "Basic"
    http_listener_name         = local.appgw_listener_http
    backend_address_pool_name  = local.appgw_backend_pool_web
    backend_http_settings_name = local.appgw_http_setting
    priority                   = 100
  }
}

# ==============================================================================
# Web Tier Virtual Machines (ASG: Web)
# ==============================================================================

resource "azurerm_network_interface" "web_nic" {
  count               = var.vm_count_per_tier
  name                = "nic-web-${var.environment}-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.web_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_application_security_group_association" "web_asg_assoc" {
  count                         = var.vm_count_per_tier
  network_interface_id          = azurerm_network_interface.web_nic[count.index].id
  application_security_group_id = var.asg_web_id
}

resource "azurerm_linux_virtual_machine" "web_vm" {
  count                           = var.vm_count_per_tier
  name                            = "vm-web-${var.environment}-${count.index + 1}"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = "Standard_B2ms"
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.web_nic[count.index].id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

# ==============================================================================
# App Tier Virtual Machines (ASG: App) + Internal Load Balancer backend
# ==============================================================================

resource "azurerm_network_interface" "app_nic" {
  count               = var.vm_count_per_tier
  name                = "nic-app-${var.environment}-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.app_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_application_security_group_association" "app_asg_assoc" {
  count                         = var.vm_count_per_tier
  network_interface_id          = azurerm_network_interface.app_nic[count.index].id
  application_security_group_id = var.asg_app_id
}

resource "azurerm_network_interface_backend_address_pool_association" "app_ilb_pool_assoc" {
  count                   = var.vm_count_per_tier
  network_interface_id    = azurerm_network_interface.app_nic[count.index].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = var.internal_lb_backend_pool_id
}

resource "azurerm_linux_virtual_machine" "app_vm" {
  count                           = var.vm_count_per_tier
  name                            = "vm-app-${var.environment}-${count.index + 1}"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = "Standard_B2ms"
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.app_nic[count.index].id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

# ==============================================================================
# Data Tier (ASG: Data)
# ==============================================================================

resource "azurerm_network_interface" "data_nic" {
  count               = var.vm_count_per_tier
  name                = "nic-data-${var.environment}-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.data_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_application_security_group_association" "data_asg_assoc" {
  count                         = var.vm_count_per_tier
  network_interface_id          = azurerm_network_interface.data_nic[count.index].id
  application_security_group_id = var.asg_data_id
}

resource "azurerm_linux_virtual_machine" "data_vm" {
  count                           = var.vm_count_per_tier
  name                            = "vm-data-${var.environment}-${count.index + 1}"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = "Standard_B2ms"
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.data_nic[count.index].id]
  tags                            = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

# ==============================================================================
# PaaS Services & Private Endpoints (Storage, SQL DB, Key Vault, Other PaaS)
# ==============================================================================

resource "random_string" "unique_suffix" {
  count   = var.deploy_paas_endpoints ? 1 : 0
  length  = 6
  special = false
  upper   = false
}

# 1. Azure Storage Account with Private Endpoint
resource "azurerm_storage_account" "sa" {
  count                         = var.deploy_paas_endpoints ? 1 : 0
  name                          = "stpaas${var.environment}${random_string.unique_suffix[0].result}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  min_tls_version               = "TLS1_2"
  public_network_access_enabled = false
  tags                          = var.tags
}

resource "azurerm_private_endpoint" "storage_pe" {
  count               = var.deploy_paas_endpoints ? 1 : 0
  name                = "pe-storage-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoints_subnet_id

  private_service_connection {
    name                           = "psc-storage-${var.environment}"
    private_connection_resource_id = azurerm_storage_account.sa[0].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = contains(keys(var.private_dns_zone_ids), "privatelink.blob.core.windows.net") ? [1] : []
    content {
      name                 = "pdz-group-storage"
      private_dns_zone_ids = [var.private_dns_zone_ids["privatelink.blob.core.windows.net"]]
    }
  }
  tags = var.tags
}

# 2. Azure SQL Database with Private Endpoint
resource "azurerm_mssql_server" "sql_server" {
  count                         = var.deploy_paas_endpoints ? 1 : 0
  name                          = "sql-paas-${var.environment}-${random_string.unique_suffix[0].result}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "12.0"
  administrator_login           = var.admin_username
  administrator_login_password  = var.admin_password
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false
  tags                          = var.tags
}

resource "azurerm_mssql_database" "sql_db" {
  count     = var.deploy_paas_endpoints ? 1 : 0
  name      = "sqldb-${var.environment}"
  server_id = azurerm_mssql_server.sql_server[0].id
  sku_name  = "S0"
  tags      = var.tags
}

resource "azurerm_private_endpoint" "sql_pe" {
  count               = var.deploy_paas_endpoints ? 1 : 0
  name                = "pe-sql-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoints_subnet_id

  private_service_connection {
    name                           = "psc-sql-${var.environment}"
    private_connection_resource_id = azurerm_mssql_server.sql_server[0].id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = contains(keys(var.private_dns_zone_ids), "privatelink.database.windows.net") ? [1] : []
    content {
      name                 = "pdz-group-sql"
      private_dns_zone_ids = [var.private_dns_zone_ids["privatelink.database.windows.net"]]
    }
  }
  tags = var.tags
}

# 3. Azure Key Vault Private Endpoint
resource "azurerm_private_endpoint" "keyvault_pe" {
  count               = var.deploy_paas_endpoints ? 1 : 0
  name                = "pe-keyvault-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoints_subnet_id

  private_service_connection {
    name                           = "psc-keyvault-${var.environment}"
    private_connection_resource_id = var.key_vault_id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = contains(keys(var.private_dns_zone_ids), "privatelink.vaultcore.azure.net") ? [1] : []
    content {
      name                 = "pdz-group-kv"
      private_dns_zone_ids = [var.private_dns_zone_ids["privatelink.vaultcore.azure.net"]]
    }
  }
  tags = var.tags
}
