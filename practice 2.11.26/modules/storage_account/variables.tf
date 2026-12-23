variable "storage_account_name" {
  description = "Globally unique name for the storage account"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group where the storage account is placed"
  type        = string
}

variable "location" {
  description = "Azure region for the storage account"
  type        = string
}

variable "account_tier" {
  description = "Tier of the storage account (Standard or Premium)"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Replication type (LRS, GRS, RAGRS, ZRS)"
  type        = string
  default     = "LRS"
}

variable "account_kind" {
  description = "Account kind (StorageV2, BlobStorage, etc.)"
  type        = string
  default     = "StorageV2"
}

variable "min_tls_version" {
  description = "Minimum TLS version"
  type        = string
  default     = "TLS1_2"
}

variable "public_network_access_enabled" {
  description = "Enable or disable public network access"
  type        = bool
  default     = true
}

variable "containers" {
  description = "List of blob containers to create"
  type        = list(string)
  default     = ["blob-container"]
}

variable "tags" {
  description = "Tags for the storage account"
  type        = map(string)
  default     = {}
}

