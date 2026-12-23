terraform {
  backend "azurerm" {
    resource_group_name  = "rg-prod"
    storage_account_name = "stprodtfstate01"
    container_name       = "tfstate"
    key                  = "prod.terraform.tfstate"
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16.0"
    }
  }
}

provider "azurerm" {
  features {}
}
