# ============================================================
# Variables - Incident Automation Module
# ============================================================

variable "l1_team_email" {
  description = "L1 support team email for alert notifications"
  type        = string
  default     = "l1-team@company.com"
}

variable "l2_team_email" {
  description = "L2 support team email for approval requests"
  type        = string
  default     = "l2-team@company.com"
}

variable "servicenow_url" {
  description = "ServiceNow instance base URL (e.g. https://yourinstance.service-now.com)"
  type        = string
  default     = "https://dev12345.service-now.com"
}

variable "servicenow_auth_header" {
  description = "ServiceNow Basic Auth header value (Base64 encoded user:pass)"
  type        = string
  sensitive   = true
  default     = "Basic <base64-encoded-credentials>"
}

variable "email_webhook_url" {
  description = "Webhook URL for sending approval emails (e.g. SendGrid Logic App connector URL)"
  type        = string
  default     = "https://prod-xx.eastus.logic.azure.com/workflows/your-email-flow"
}

# FIX: Storage account name must be alphanumeric only, 3-24 chars
# Use a pre-computed name instead of replace() in resource block
variable "func_sa_name" {
  description = "Storage account name for Function App (alphanumeric, 3-24 chars, globally unique)"
  type        = string
  default     = "myappfuncsa"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.func_sa_name))
    error_message = "Storage account name must be 3-24 lowercase alphanumeric characters only."
  }
}
# Shared variables (mirrors main infra variables.tf)

variable "prefix" {
  description = "Prefix for all resource names (must match main infra)"
  type        = string
  default     = "myapp"
}

variable "resource_group_name" {
  description = "Name of the existing resource group (created by main infra)"
  type        = string
  default     = "myapp-prod-rg"
}

variable "location" {
  description = "Azure region (must match main infra)"
  type        = string
  default     = "East US"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Production"
    Project     = "MyApp"
    ManagedBy   = "Terraform"
  }
}
