resource_groups = {
  rg1 = {
    name     = "rg-dev"
    location = "eastus"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-dev"
    address_space       = ["10.10.0.0/16"]
    location            = "eastus"
    resource_group_name = "rg-dev"
  }
}

subnets = {
  subnet1 = {
    name                 = "snet-dev"
    resource_group_name  = "rg-dev"
    virtual_network_name = "vnet-dev"
    address_prefixes     = ["10.10.1.0/24"]
  }
}

nsgs = {
  nsg1 = {
    name                 = "nsg-dev"
    location             = "eastus"
    resource_group_name  = "rg-dev"
    subnet_name          = "snet-dev"
    virtual_network_name = "vnet-dev"
  }
}

nat_gateways = {
  nat1 = {
    name                 = "nat-dev"
    location             = "eastus"
    resource_group_name  = "rg-dev"
    subnet_name          = "snet-dev"
    virtual_network_name = "vnet-dev"
  }
}

storage_accounts = {
  sa1 = {
    name                = "stdevtfstate01"
    resource_group_name = "rg-dev"
    location            = "eastus"
    container_name      = "tfstate"
  }
}

vms = {
  vm1 = {
    name                 = "dev-vm-01"
    os_type              = "linux"
    location             = "eastus"
    resource_group_name  = "rg-dev"
    subnet_name          = "snet-dev"
    virtual_network_name = "vnet-dev"
    size                 = "Standard_B2s"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Standard_LRS"
  }
  vm2 = {
    name                 = "dev-vm-02"
    os_type              = "windows"
    location             = "eastus"
    resource_group_name  = "rg-dev"
    subnet_name          = "snet-dev"
    virtual_network_name = "vnet-dev"
    size                 = "Standard_B2s"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Standard_LRS"
  }
}
