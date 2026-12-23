rgs = {
  rg1 = {
    name     = "rg-nextops-qa"
    location = "East US"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-nextops-qa"
    location            = "East US"
    resource_group_name = "rg-nextops-qa"
    address_space       = ["10.20.0.0/16"]
  }
}

subnets = {
  subnet1 = {
    name                 = "frontend-subnet"
    resource_group_name  = "rg-nextops-qa"
    virtual_network_name = "vnet-nextops-qa"
    address_prefixes     = ["10.20.1.0/24"]
  }
}

vms = {
  vm1 = {
    vm_name             = "vm-nextops-qa"
    location            = "East US"
    resource_group_name = "rg-nextops-qa"
    vnet_name           = "vnet-nextops-qa"
    subnet_name         = "frontend-subnet"
    vm_size             = "Standard_F1als_v7"
    admin_username      = "azureuser"
    admin_password      = "ChangeMe@Qa123!"
  }
}
