variable "resource_group_name" {
  type        = string
  description = "Resource group for Axion Application"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "prefix" {
  type        = string
  description = "Prefix for resources"
  default     = "contoso"
}

variable "ingress_subnet_id" {
  type        = string
  description = "Subnet ID for Tier 1 Application Gateway + WAF"
}

variable "web_subnet_id" {
  type        = string
  description = "Subnet ID for Tier 2 Web VM"
}

variable "app_subnet_id" {
  type        = string
  description = "Subnet ID for Tier 3 Application VM"
}

variable "data_subnet_id" {
  type        = string
  description = "Subnet ID for Tier 4 Database VM"
}

variable "vm_size" {
  type        = string
  description = "VM Size for the Linux VMs"
  default     = "Standard_B2s"
}

variable "admin_username" {
  type        = string
  description = "Admin username for the Linux VMs"
  default     = "azureuser"
}

variable "key_vault_id" {
  type        = string
  description = "Key Vault ID for storing SSH keys and secrets (Tier 5 Security)"
}

variable "tags" {
  type        = map(string)
  description = "Common tags"
  default     = {}
}
