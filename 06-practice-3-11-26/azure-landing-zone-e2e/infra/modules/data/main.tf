resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. Azure Storage Account (Blobs, Queues, Files)
resource "azurerm_storage_account" "storage" {
  name                     = "stg${replace(var.project_name, "-", "")}${random_string.storage_suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  tags = {
    Environment = var.environment
    Function    = "MediaAndQueueStorage"
  }
}

# Blob Container for product images & customer receipts
resource "azurerm_storage_container" "media_container" {
  name                  = "media"
  storage_account_name  = azurerm_storage_account.storage.name
  container_access_type = "blob"
}

# Queue for async event decoupling (e.g. order-processing queue)
resource "azurerm_storage_queue" "order_queue" {
  name                 = "order-events"
  storage_account_name = azurerm_storage_account.storage.name
}

# 2. Azure Cosmos DB Account (NoSQL - Global Catalog)
resource "azurerm_cosmosdb_account" "cosmos" {
  name                = "cosmos-${var.project_name}-${random_string.storage_suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  tags = {
    Environment = var.environment
    Function    = "ProductCatalogNoSQL"
  }
}

# Cosmos SQL Database
resource "azurerm_cosmosdb_sql_database" "catalog_db" {
  name                = "catalog-db"
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.cosmos.name
}

# Cosmos Container for Products
resource "azurerm_cosmosdb_sql_container" "products_container" {
  name                = "products"
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.cosmos.name
  database_name       = azurerm_cosmosdb_sql_database.catalog_db.name
  partition_key_path  = "/category"
}

# 3. Azure SQL Database (Relational ACID - Order History & Payments)
resource "azurerm_mssql_server" "sql_server" {
  name                         = "sql-${var.project_name}-${random_string.storage_suffix.result}"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.admin_username
  administrator_login_password = var.admin_password
  minimum_tls_version          = "1.2"

  tags = {
    Environment = var.environment
    Function    = "OrderDatabase"
  }
}

resource "azurerm_mssql_database" "orders_db" {
  name           = "sqldb-orders"
  server_id      = azurerm_mssql_server.sql_server.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb    = 5
  sku_name       = "Basic"
  zone_redundant = false

  tags = {
    Environment = var.environment
  }
}

# Allow Azure Services to access SQL
resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

