variable "azure_location" {
  description = "The Azure region to deploy Rajesh Cements resources into"
  type        = string
  default     = "Central India"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-rajesh-cements-prod"
}

variable "environment" {
  description = "Environment identifier"
  type        = string
  default     = "production"
}

variable "vnet_address_space" {
  description = "Virtual Network CIDR block"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  description = "Workload subnet CIDR block"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "admin_username" {
  description = "Admin username for all 3 Ubuntu Linux Virtual Machines"
  type        = string
  default     = "rajeshadmin"
}

variable "db_vm_size" {
  description = "Azure VM SKU for PostgreSQL Database Tier"
  type        = string
  default     = "Standard_B2s"
}

variable "backend_vm_size" {
  description = "Azure VM SKU for FastAPI Microservices Tier"
  type        = string
  default     = "Standard_B2s"
}

variable "frontend_vm_size" {
  description = "Azure VM SKU for Nginx / React Dashboard Tier"
  type        = string
  default     = "Standard_B1s"
}
