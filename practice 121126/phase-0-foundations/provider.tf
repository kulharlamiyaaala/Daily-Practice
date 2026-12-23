terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5.0"
    }
  }

  # Once backend resources are provisioned, uncomment and populate this block:
  # backend "azurerm" {
  #   resource_group_name  = "rg-alz-tfstate-dev-eus-01"
  #   storage_account_name = "<storage_account_name>"
  #   container_name       = "tfstate"
  #   key                  = "phase0.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {}
}
