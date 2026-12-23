variable "vms" {}

variable "admin_username" {
  default = "azureuser"
}

variable "admin_password" {
  sensitive = true
}

variable "allowed_ssh_cidr" {
  default = "*"
}
