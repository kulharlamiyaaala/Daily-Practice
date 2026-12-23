variable "resource_group_name" {
  description = "Resource Group for Shared Services"
  type        = string
}

variable "location" {
  description = "Azure Region for Shared Services"
  type        = string
}

variable "prefix" {
  description = "Naming prefix for resources"
  type        = string
  default     = "finbank"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

