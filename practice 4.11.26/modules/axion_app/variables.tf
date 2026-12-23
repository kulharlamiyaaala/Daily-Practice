variable "resource_group_name" {
  description = "Resource Group where the Axion workload will be deployed (e.g. Spoke Prod)"
  type        = string
}

variable "location" {
  description = "Azure Region for Axion resources"
  type        = string
}

variable "prefix" {
  description = "Naming prefix for resources"
  type        = string
  default     = "finsecure"
}

variable "agw_subnet_id" {
  description = "Subnet ID for Application Gateway"
  type        = string
}

variable "web_subnet_id" {
  description = "Subnet ID for Frontend Web Tier"
  type        = string
}

variable "app_subnet_id" {
  description = "Subnet ID for Backend App Tier"
  type        = string
}

variable "data_subnet_id" {
  description = "Subnet ID for Database Tier"
  type        = string
}

variable "key_vault_id" {
  description = "ID of Key Vault for storing DB secrets"
  type        = string
}

variable "vm_size" {
  description = "SKU for Axion tier VMs (Standard_F1as_v7 - 1 vCPU, 4GB RAM, Gen2, unrestricted in eastus2)"
  type        = string
  default     = "Standard_F1as_v7"
}

variable "admin_username" {
  description = "Admin username for the Linux VMs"
  type        = string
  default     = "azureuser"
}

variable "tags" {
  description = "Tags to apply to Axion resources"
  type        = map(string)
  default     = {}
}

