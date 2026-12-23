# ============================================================
# Variables
# ============================================================

variable "prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "myapp"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "myapp-rg"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "East US"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Production"
    Project     = "MyApp"
    ManagedBy   = "Terraform"
  }
}

# ── Networking ───────────────────────────────────────────────
variable "vnet_address_space" {
  description = "VNet CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "frontend_subnet_cidr" {
  description = "Frontend subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "backend_subnet_cidr" {
  description = "Backend subnet CIDR"
  type        = string
  default     = "10.0.2.0/24"
}

variable "database_subnet_cidr" {
  description = "Database subnet CIDR"
  type        = string
  default     = "10.0.3.0/24"
}

variable "bastion_subnet_cidr" {
  description = "Bastion subnet CIDR (must be /26 or larger)"
  type        = string
  default     = "10.0.4.0/26"
}

variable "backend_lb_private_ip" {
  description = "Static private IP for internal backend load balancer"
  type        = string
  default     = "10.0.2.10"
}

# ── DNS ──────────────────────────────────────────────────────
variable "dns_zone_name" {
  description = "Public DNS zone domain name"
  type        = string
  default     = "myapp.example.com"
}

# ── VM Config ────────────────────────────────────────────────
variable "frontend_vm_size" {
  description = "VM size for frontend VMs"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "backend_vm_size" {
  description = "VM size for backend VMs"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access (via Bastion)"
  type        = string
  sensitive   = true
}

# ── Database ─────────────────────────────────────────────────
variable "db_admin_username" {
  description = "PostgreSQL administrator login"
  type        = string
  default     = "pgadmin"
  sensitive   = true
}

variable "db_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Name of the PostgreSQL database"
  type        = string
  default     = "appdb"
}

variable "db_sku_name" {
  description = "PostgreSQL Flexible Server SKU"
  type        = string
  default     = "GP_Standard_D4s_v3"
}

