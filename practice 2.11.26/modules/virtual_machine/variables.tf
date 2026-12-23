variable "vm_name" {
  description = "Name of the Virtual Machine"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group where the VM will reside"
  type        = string
}

variable "location" {
  description = "Azure region for the VM"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the VM NIC will be attached"
  type        = string
}

variable "private_ip_address" {
  description = "Static private IP address for VM (optional, dynamic if null)"
  type        = string
  default     = null
}

variable "vm_size" {
  description = "Size of the VM"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VM (optional, will enable password auth if provided)"
  type        = string
  default     = null
  sensitive   = true
}

variable "admin_ssh_public_key" {
  description = "Public SSH key for authentication (optional if password is used)"
  type        = string
  default     = null
}

variable "enable_public_ip" {
  description = "Whether to attach a Public IP to the VM"
  type        = bool
  default     = true
}

variable "create_nsg" {
  description = "Whether to create a Network Security Group allowing SSH"
  type        = bool
  default     = true
}

variable "ssh_source_address_prefix" {
  description = "CIDR allowed to SSH into the VM"
  type        = string
  default     = "*"
}

variable "os_disk_type" {
  description = "OS disk storage type"
  type        = string
  default     = "Standard_LRS"
}

variable "image_publisher" {
  description = "OS image publisher"
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "OS image offer"
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "image_sku" {
  description = "OS image SKU"
  type        = string
  default     = "22_04-lts-gen2"
}

variable "image_version" {
  description = "OS image version"
  type        = string
  default     = "latest"
}

variable "tags" {
  description = "Tags for the VM and its resources"
  type        = map(string)
  default     = {}
}

