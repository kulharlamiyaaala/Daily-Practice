variable "root_mg_name" {
  description = "Unique ID for the top-level Management Group"
  type        = string
  default     = "mg-enterprise"
}

variable "root_mg_display_name" {
  description = "Display name for the top-level Management Group"
  type        = string
  default     = "Enterprise Root"
}

variable "allowed_locations" {
  description = "List of approved Azure regions for company workloads"
  type        = list(string)
  default     = ["eastus", "eastus2", "centralus"]
}
