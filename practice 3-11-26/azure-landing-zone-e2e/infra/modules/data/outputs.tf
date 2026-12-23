output "storage_account_name" { value = azurerm_storage_account.storage.name }
output "storage_primary_access_key" { 
  value     = azurerm_storage_account.storage.primary_access_key 
  sensitive = true 
}
output "storage_primary_connection_string" { 
  value     = azurerm_storage_account.storage.primary_connection_string 
  sensitive = true 
}
output "storage_primary_blob_endpoint" { value = azurerm_storage_account.storage.primary_blob_endpoint }
output "cosmos_endpoint" { value = azurerm_cosmosdb_account.cosmos.endpoint }
output "cosmos_primary_key" { 
  value     = azurerm_cosmosdb_account.cosmos.primary_key 
  sensitive = true 
}
output "sql_server_fqdn" { value = azurerm_mssql_server.sql_server.fully_qualified_domain_name }
output "sql_database_name" { value = azurerm_mssql_database.orders_db.name }
