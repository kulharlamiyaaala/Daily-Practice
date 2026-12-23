terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "kulhar"
    storage_account_name = "storagedontdelete"
    container_name       = "devcontainer"
    key                  = "dev.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}
