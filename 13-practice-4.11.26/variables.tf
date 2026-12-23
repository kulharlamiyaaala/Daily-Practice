variable "location" {
  description = "The Azure Region for all resources"
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Naming prefix for Contoso FinSecure resources"
  type        = string
  default     = "finsecure"
}

variable "hub_address_space" {
  description = "Address space for Hub Virtual Network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "hub_subnets" {
  description = "Subnet CIDR blocks for the Hub"
  type = object({
    firewall        = string
    bastion         = string
    gateway         = string
    shared_services = string
  })
  default = {
    firewall        = "10.0.1.0/24"
    bastion         = "10.0.3.0/24"
    gateway         = "10.0.4.0/24"
    shared_services = "10.0.5.0/24"
  }
}

variable "spokes" {
  description = "Generic configuration map for all Spoke VNets (Prod, Dev, Test)"
  type = map(object({
    rg_name       = string
    address_space = list(string)
    subnets = object({
      agw_waf = string
      web     = string
      app     = string
      data    = string
      pe      = string
    })
  }))
  default = {
    prod = {
      rg_name       = "rg-spoke-prod"
      address_space = ["10.1.0.0/16"]
      subnets = {
        agw_waf = "10.1.1.0/24"
        web     = "10.1.2.0/24"
        app     = "10.1.3.0/24"
        data    = "10.1.4.0/24"
        pe      = "10.1.5.0/24"
      }
    }
    dev = {
      rg_name       = "rg-spoke-dev"
      address_space = ["10.2.0.0/16"]
      subnets = {
        agw_waf = "10.2.1.0/24"
        web     = "10.2.2.0/24"
        app     = "10.2.3.0/24"
        data    = "10.2.4.0/24"
        pe      = "10.2.5.0/24"
      }
    }
    test = {
      rg_name       = "rg-spoke-test"
      address_space = ["10.3.0.0/16"]
      subnets = {
        agw_waf = "10.3.1.0/24"
        web     = "10.3.2.0/24"
        app     = "10.3.3.0/24"
        data    = "10.3.4.0/24"
        pe      = "10.3.5.0/24"
      }
    }
  }
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Environment        = "Enterprise"
    Project            = "Contoso-FinSecure-Landing-Zone"
    ComplianceScope    = "PCI-DSS-v4.0"
    DataClassification = "Confidential-Financial"
    ManagedBy          = "Terraform"
  }
}
