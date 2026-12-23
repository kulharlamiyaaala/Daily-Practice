terraform {
  backend "azurerm" {
    resource_group_name  = "rg-qat"
    storage_account_name = "stqattfstate01"
    container_name       = "tfstate"
    key                  = "qat.terraform.tfstate"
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
