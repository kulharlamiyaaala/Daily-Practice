variable "subscription_id" {
  type        = string
  description = "Target Azure Subscription ID"
  default     = ""
}

variable "location" {
  type        = string
  default     = "eastus"
  description = "Azure Region for hosting resources"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "Environment identifier (e.g., dev, qa, prod)"
}

variable "batch_size" {
  type        = number
  default     = 100
  description = "Batch size for Graph API application scan"
}

variable "servicenow_instance_url" {
  type        = string
  default     = "https://yourinstance.service-now.com"
  description = "ServiceNow Base Instance URL"
}

variable "servicenow_auth_token" {
  type        = string
  default     = "YWRtaW46VGVtcFBhc3N3b3JkMTIzIQ==" # Base64 encoded 'username:password'
  description = "ServiceNow Basic Auth Token (Base64 encoded)"
  sensitive   = true
}

variable "teams_webhook_url" {
  type        = string
  default     = "https://outlook.office.com/webhook/dummy-endpoint"
  description = "Microsoft Teams Incoming Webhook or Connector URL for notifications"
  sensitive   = true
}

variable "alert_email_dl" {
  type        = string
  default     = "cloudops-alerts@enterprise.com"
  description = "Primary team Distribution List to receive fallback or summary notifications"
}

variable "tags" {
  type        = map(string)
  default     = {
    Project     = "App-Credential-Expiry-Monitoring"
    ManagedBy   = "Terraform"
    Environment = "Production"
    Scale       = "100-Apps"
  }
}

