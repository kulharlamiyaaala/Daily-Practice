rgs = {
  rg1 = {
    name     = "rg-nextops-prod"
    location = "East US"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-nextops-prod"
    location            = "East US"
    resource_group_name = "rg-nextops-prod"
    address_space       = ["10.30.0.0/16"]
  }
}

subnets = {
  subnet1 = {
    name                 = "frontend-subnet"
    resource_group_name  = "rg-nextops-prod"
    virtual_network_name = "vnet-nextops-prod"
    address_prefixes     = ["10.30.1.0/24"]
  }
}

vms = {
  vm1 = {
    vm_name             = "vm-nextops-prod"
    location            = "East US"
    resource_group_name = "rg-nextops-prod"
    vnet_name           = "vnet-nextops-prod"
    subnet_name         = "frontend-subnet"
    vm_size             = "Standard_F1als_v7"
    admin_username      = "azureuser"
    admin_password      = "ChangeMe@Prod123!"
  }
}
