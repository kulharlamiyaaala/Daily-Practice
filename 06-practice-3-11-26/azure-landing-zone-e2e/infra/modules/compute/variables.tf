variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "project_name" { type = string }
variable "environment" { type = string }
variable "app_subnet_id" { type = string }
variable "storage_account_name" { type = string }
variable "storage_account_access_key" { 
  type      = string 
  sensitive = true 
}
variable "storage_connection_string" { 
  type      = string 
  sensitive = true 
}
variable "app_insights_connection_string" { 
  type      = string 
  sensitive = true 
}
variable "cosmos_endpoint" { type = string }
variable "cosmos_primary_key" { 
  type      = string 
  sensitive = true 
}
variable "sql_server_fqdn" { type = string }
variable "sql_database_name" { type = string }
variable "admin_username" { type = string }
variable "admin_password" { 
  type      = string 
  sensitive = true 
}
