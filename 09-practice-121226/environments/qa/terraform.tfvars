rgs = {
  "rg-nextops-qa" = {
    location = "eastus"
  }
}

vnets = {
  "vnet-nextops-qa" = {
    location      = "eastus"
    rg_name       = "rg-nextops-qa"
    address_space = ["10.20.0.0/16"]
  }
}

subnets = {
  "frontend-subnet" = {
    rg_name        = "rg-nextops-qa"
    vnet_name      = "vnet-nextops-qa"
    address_prefix = "10.20.1.0/24"
  }
}

vms = {
  "nextops-qa-vm" = {
    size        = "Standard_B2s"
    location    = "eastus"
    rg_name     = "rg-nextops-qa"
    vnet_name   = "vnet-nextops-qa"
    subnet_name = "frontend-subnet"
  }
}

# Replace with a strong password (do not commit real passwords to Git)
admin_password = "ChangeMe@12345!"
