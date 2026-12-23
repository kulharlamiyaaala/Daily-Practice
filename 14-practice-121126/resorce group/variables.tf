variable "project_name" {
  description = "Name of the project or workload"
  type        = string
  default     = "alz-practice"
}

variable "environment" {
  description = "Target deployment environment (dev, stage, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region where resources will be provisioned"
  type        = string
  default     = "East US"
}

variable "location_short" {
  description = "Short code for the Azure region (e.g., eus, wus, uks)"
  type        = string
  default     = "eus"
}

variable "common_tags" {
  description = "Baseline tags applied across all resources for governance"
  type        = map(string)
  default = {
    CostCenter  = "DevOps-101"
    Owner       = "Platform-Team"
    LandingZone = "CAF-Foundation"
  }
}
