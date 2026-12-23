location = "eastus2"
prefix   = "finsecure"

hub_address_space = ["10.0.0.0/16"]

hub_subnets = {
  firewall        = "10.0.1.0/24"
  bastion         = "10.0.3.0/24"
  gateway         = "10.0.4.0/24"
  shared_services = "10.0.5.0/24"
}

spokes = {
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

tags = {
  Environment        = "Enterprise"
  Project            = "Contoso-FinSecure-Landing-Zone"
  ComplianceScope    = "PCI-DSS-v4.0"
  DataClassification = "Confidential-Financial"
  ManagedBy          = "Terraform"
}
