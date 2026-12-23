# ============================================================
# Provider + shared data sources for incident-automation module
# ============================================================

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
  required_version = ">= 1.5.0"
}

provider "azurerm" {
  features {}
}

# ── Re-use existing resource group from main infra ───────────
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# ── Re-use VMs created in main infra ─────────────────────────
data "azurerm_linux_virtual_machine" "frontend" {
  count               = 2
  name                = "${var.prefix}-frontend-vm-${count.index + 1}"
  resource_group_name = var.resource_group_name
}

data "azurerm_linux_virtual_machine" "backend" {
  count               = 2
  name                = "${var.prefix}-backend-vm-${count.index + 1}"
  resource_group_name = var.resource_group_name
}

# ── Re-use LBs and DB from main infra ────────────────────────
data "azurerm_lb" "backend" {
  name                = "${var.prefix}-backend-lb"
  resource_group_name = var.resource_group_name
}

data "azurerm_postgresql_flexible_server" "main" {
  name                = "${var.prefix}-postgresql"
  resource_group_name = var.resource_group_name
}

# ── Override resource references in monitoring.tf ────────────
# monitoring.tf uses azurerm_linux_virtual_machine.frontend/backend,
# azurerm_lb.backend, azurerm_postgresql_flexible_server.main — 
# these locals make the data sources match those names cleanly.
locals {
  frontend_vms = data.azurerm_linux_virtual_machine.frontend
  backend_vms  = data.azurerm_linux_virtual_machine.backend
}

