rgs = {
  rg1 = {
    name     = "rg-nextops-dev"
    location = "East US"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-nextops-dev"
    location            = "East US"
    resource_group_name = "rg-nextops-dev"
    address_space       = ["10.10.0.0/16"]
  }
}

subnets = {
  subnet1 = {
    name                 = "frontend-subnet"
    resource_group_name  = "rg-nextops-dev"
    virtual_network_name = "vnet-nextops-dev"
    address_prefixes     = ["10.10.1.0/24"]
  }
}

vms = {
  vm1 = {
    vm_name             = "vm-nextops-dev"
    location            = "East US"
    resource_group_name = "rg-nextops-dev"
    vnet_name           = "vnet-nextops-dev"
    subnet_name         = "frontend-subnet"
    vm_size             = "Standard_F1als_v7"
    admin_username      = "azureuser"
    admin_password      = "ChangeMe@Dev123!"
  }
}
