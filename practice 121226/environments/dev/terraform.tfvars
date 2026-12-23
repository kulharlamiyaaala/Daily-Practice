rgs = {
  "rg-nextops-dev" = {
    location = "eastus"
  }
}

vnets = {
  "vnet-nextops-dev" = {
    location      = "eastus"
    rg_name       = "rg-nextops-dev"
    address_space = ["10.10.0.0/16"]
  }
}

subnets = {
  "frontend-subnet" = {
    rg_name        = "rg-nextops-dev"
    vnet_name      = "vnet-nextops-dev"
    address_prefix = "10.10.1.0/24"
  }
}

vms = {
  "nextops-dev-vm" = {
    size        = "Standard_B2s"
    location    = "eastus"
    rg_name     = "rg-nextops-dev"
    vnet_name   = "vnet-nextops-dev"
    subnet_name = "frontend-subnet"
  }
}

# Replace with a strong password (do not commit real passwords to Git)
admin_password = "ChangeMe@12345!"
