rgs = {
  "rg-nextops-prod" = {
    location = "eastus"
  }
}

vnets = {
  "vnet-nextops-prod" = {
    location      = "eastus"
    rg_name       = "rg-nextops-prod"
    address_space = ["10.30.0.0/16"]
  }
}

subnets = {
  "frontend-subnet" = {
    rg_name        = "rg-nextops-prod"
    vnet_name      = "vnet-nextops-prod"
    address_prefix = "10.30.1.0/24"
  }
}

vms = {
  "nextops-prod-vm" = {
    size        = "Standard_D2s_v3"
    location    = "eastus"
    rg_name     = "rg-nextops-prod"
    vnet_name   = "vnet-nextops-prod"
    subnet_name = "frontend-subnet"
  }
}

# Replace with a strong password (do not commit real passwords to Git)
admin_password = "ChangeMe@12345!"
