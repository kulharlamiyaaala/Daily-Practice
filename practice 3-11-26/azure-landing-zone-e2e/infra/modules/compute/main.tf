# 1. App Service Plan (Linux)
resource "azurerm_service_plan" "app_plan" {
  name                = "asp-${var.project_name}-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "B1" # Cost-effective for dev/practice, upgradeable to P1v2

  tags = {
    Environment = var.environment
  }
}

# 2. Azure Linux Web App (Containerized Node.js Web App)
resource "azurerm_linux_web_app" "web_app" {
  name                = "app-${var.project_name}-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.app_plan.id
  https_only          = true

  identity {
    type = "SystemAssigned" # Microsoft Entra ID Managed Identity
  }

  site_config {
    always_on = true
    application_stack {
      node_version = "20-lts"
    }
  }

  app_settings = {
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = var.app_insights_connection_string
    "NODE_ENV"                              = "production"
    "COSMOS_ENDPOINT"                       = var.cosmos_endpoint
    "COSMOS_KEY"                            = var.cosmos_primary_key
    "SQL_SERVER"                            = var.sql_server_fqdn
    "SQL_DATABASE"                          = var.sql_database_name
    "STORAGE_CONNECTION_STRING"             = var.storage_connection_string
  }

  tags = {
    Environment = var.environment
    Function    = "StorefrontAPI"
  }
}

# 3. Azure Function App (Serverless Event Handler)
resource "azurerm_service_plan" "func_plan" {
  name                = "asp-func-${var.project_name}-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "Y1" # Dynamic Serverless Consumption Tier
}

resource "azurerm_linux_function_app" "func_app" {
  name                       = "func-${var.project_name}-${var.environment}"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  service_plan_id            = azurerm_service_plan.func_plan.id
  storage_account_name       = var.storage_account_name
  storage_account_access_key = var.storage_account_access_key

  site_config {
    application_stack {
      node_version = "20"
    }
  }

  app_settings = {
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = var.app_insights_connection_string
    "FUNCTIONS_WORKER_RUNTIME"              = "node"
  }

  tags = {
    Environment = var.environment
    Function    = "EventProcessor"
  }
}

# 4. Azure Virtual Machine (Batch Worker / CI/CD Runner)
resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-${var.project_name}-worker"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.app_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "batch_worker" {
  name                            = "vm-${var.project_name}-worker"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = "Standard_B1s"
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
    Function    = "BatchWorker"
  }
}
