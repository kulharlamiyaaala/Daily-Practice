variable "environment" {
  description = "Environment name (prod or dev)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group Name for Workloads"
  type        = string
}

variable "location" {
  description = "Azure region for workloads"
  type        = string
}

variable "tags" {
  description = "Tags for workload resources"
  type        = map(string)
  default     = {}
}

variable "appgw_subnet_id" {
  description = "Subnet ID for Application Gateway"
  type        = string
}

variable "web_subnet_id" {
  description = "Subnet ID for Web VMs"
  type        = string
}

variable "app_subnet_id" {
  description = "Subnet ID for App VMs"
  type        = string
}

variable "data_subnet_id" {
  description = "Subnet ID for Data VMs / DB"
  type        = string
}

variable "private_endpoints_subnet_id" {
  description = "Subnet ID for Private Endpoints (optional)"
  type        = string
  default     = null
}

variable "asg_web_id" {
  description = "Application Security Group ID for Web tier"
  type        = string
}

variable "asg_app_id" {
  description = "Application Security Group ID for App tier"
  type        = string
}

variable "asg_data_id" {
  description = "Application Security Group ID for Data tier"
  type        = string
}

variable "internal_lb_backend_pool_id" {
  description = "Backend pool ID of Internal Load Balancer"
  type        = string
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Admin password for VMs"
  type        = string
  default     = "P@ssw0rdAzure2026!"
}

variable "vm_count_per_tier" {
  description = "Number of VMs per tier (diagram shows multiple VMs per tier)"
  type        = number
  default     = 2
}

variable "key_vault_id" {
  description = "Resource ID of Key Vault for private endpoint"
  type        = string
  default     = null
}

variable "private_dns_zone_ids" {
  description = "Map of Private DNS Zone IDs"
  type        = map(string)
  default     = {}
}

variable "deploy_paas_endpoints" {
  description = "Whether to deploy PaaS resources (Storage, SQL, Key Vault Private Endpoints)"
  type        = bool
  default     = false
}

