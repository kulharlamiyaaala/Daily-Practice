variable "scope_id" {
  type        = string
  description = "Target Resource Group or Subscription ID to assign the Azure Governance Policies"
}

variable "prefix" {
  type        = string
  description = "Prefix for policy assignment naming"
  default     = "contoso"
}
