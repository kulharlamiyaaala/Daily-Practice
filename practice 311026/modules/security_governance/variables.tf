variable "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace ID"
  type        = string
}

variable "subscription_id" {
  description = "Target Azure Subscription ID"
  type        = string
}

variable "enable_defender_for_cloud" {
  description = "Whether to enable Defender for Cloud standard tier across key services"
  type        = bool
  default     = true
}

