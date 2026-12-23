variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "alz"
}

variable "project_name_clean" {
  description = "Clean alphanumeric string for resources that prohibit hyphens (e.g., storage accounts)"
  type        = string
  default     = "alz"
}

variable "environment" {
  description = "Target environment"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "East US"
}

variable "location_short" {
  description = "Short region code"
  type        = string
  default     = "eus"
}

variable "common_tags" {
  description = "Default tags for all resources"
  type        = map(string)
  default = {
    Owner       = "Platform-Engineers"
    ManagedBy   = "Terraform"
    Environment = "Core-State"
  }
}
