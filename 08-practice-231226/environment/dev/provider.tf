terraform {
  backend "azurerm" {
    resource_group_name  = "rg-dev"
    storage_account_name = "stdevtfstate01"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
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
