variable "environment" {
  type    = string
  default = "hub"
}

variable "location" {
  type    = string
  default = "East US"
}

variable "location_short" {
  type    = string
  default = "eus"
}

variable "hub_address_space" {
  type    = string
  default = "10.0.0.0/16"
}

variable "gateway_subnet_cidr" {
  type    = string
  default = "10.0.0.0/24"
}

variable "firewall_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "bastion_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "shared_subnet_cidr" {
  type    = string
  default = "10.0.3.0/24"
}

variable "common_tags" {
  type = map(string)
  default = {
    LandingZone = "Connectivity"
    ManagedBy   = "Terraform"
  }
}
