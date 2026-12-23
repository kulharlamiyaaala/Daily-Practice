variable "resource_group_name" {
  description = "Name of the resource group for shared services"
  type        = string
}

variable "location" {
  description = "Azure region for shared services"
  type        = string
}

variable "tags" {
  description = "Common tags for resources"
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_name" {
  description = "Name of central Log Analytics Workspace"
  type        = string
  default     = "law-central-shared"
}

variable "retention_in_days" {
  description = "Log retention in days"
  type        = number
  default     = 30
}

variable "automation_account_name" {
  description = "Name of Azure Automation Account for update management"
  type        = string
  default     = "aa-central-mgmt"
}

variable "recovery_services_vault_name" {
  description = "Name of Recovery Services Vault for central backup"
  type        = string
  default     = "rsv-central-backup"
}

variable "key_vault_name" {
  description = "Name of Central Azure Key Vault"
  type        = string
}

variable "tenant_id" {
  description = "Azure Active Directory Tenant ID"
  type        = string
}

