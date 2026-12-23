variable "project_name" {
  type        = string
  description = "Base name for all resources in this landing zone"
  default     = "dhondu-cloudmart"
}

variable "environment" {
  type        = string
  description = "Deployment environment (dev, staging, prod)"
  default     = "prod"
}

variable "location" {
  type        = string
  description = "Azure region where resources will be provisioned"
  default     = "eastus"
}

variable "vnet_cidr" {
  type        = string
  description = "Address space for the Virtual Network"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for public ingress subnet"
  default     = "10.0.1.0/24"
}

variable "app_subnet_cidr" {
  type        = string
  description = "CIDR block for application/compute subnet"
  default     = "10.0.2.0/24"
}

variable "data_subnet_cidr" {
  type        = string
  description = "CIDR block for database & storage subnet"
  default     = "10.0.3.0/24"
}

variable "admin_username" {
  type        = string
  description = "Administrator username for VM and SQL Database"
  default     = "azureadmin"
}

variable "admin_password" {
  type        = string
  description = "Administrator password for VM and SQL Database"
  sensitive   = true
  default     = "P@ssw0rdDhondu2026!"
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly cost budget threshold in USD"
  default     = 250
}

variable "alert_email" {
  type        = string
  description = "Notification email for budget and security alerts"
  default     = "devops-admin@example.com"
}

