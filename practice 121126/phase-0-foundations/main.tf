resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. State Storage Resource Group
resource "azurerm_resource_group" "tfstate_rg" {
  name     = "rg-${var.project_name}-tfstate-${var.environment}-${var.location_short}-01"
  location = var.location

  tags = merge(var.common_tags, {
    Purpose = "Terraform-Remote-State"
  })
}

# 2. Storage Account for Terraform State
resource "azurerm_storage_account" "tfstate_sa" {
  name                     = "st${var.project_name_clean}tfstate${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.tfstate_rg.name
  location                 = azurerm_resource_group.tfstate_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  enable_https_traffic_only = true

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 30
    }
  }

  tags = merge(var.common_tags, {
    Purpose = "Terraform-Remote-State"
  })
}

# 3. Blob Container for state files
resource "azurerm_storage_container" "tfstate_container" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate_sa.name
  container_access_type = "private"
}
