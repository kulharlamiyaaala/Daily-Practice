variable "resource_group_name" {
  type        = string
  description = "Name of the resource group for Shared Services"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
}

variable "prefix" {
  type        = string
  description = "Prefix for naming resources"
  default     = "contoso"
}

variable "tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
  default     = {}
}
