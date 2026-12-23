resource_groups = {
  rg1 = {
    name     = "rg-prod"
    location = "eastus"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-prod"
    address_space       = ["10.30.0.0/16"]
    location            = "eastus"
    resource_group_name = "rg-prod"
  }
}

subnets = {
  subnet1 = {
    name                 = "snet-prod"
    resource_group_name  = "rg-prod"
    virtual_network_name = "vnet-prod"
    address_prefixes     = ["10.30.1.0/24"]
  }
}

nsgs = {
  nsg1 = {
    name                 = "nsg-prod"
    location             = "eastus"
    resource_group_name  = "rg-prod"
    subnet_name          = "snet-prod"
    virtual_network_name = "vnet-prod"
  }
}

nat_gateways = {
  nat1 = {
    name                 = "nat-prod"
    location             = "eastus"
    resource_group_name  = "rg-prod"
    subnet_name          = "snet-prod"
    virtual_network_name = "vnet-prod"
  }
}

storage_accounts = {
  sa1 = {
    name                = "stprodtfstate01"
    resource_group_name = "rg-prod"
    location            = "eastus"
    container_name      = "tfstate"
  }
}

vms = {
  vm1 = {
    name                 = "prod-vm-01"
    os_type              = "linux"
    location             = "eastus"
    resource_group_name  = "rg-prod"
    subnet_name          = "snet-prod"
    virtual_network_name = "vnet-prod"
    size                 = "Standard_D2s_v3"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Premium_LRS"
  }
  vm2 = {
    name                 = "prod-vm-02"
    os_type              = "windows"
    location             = "eastus"
    resource_group_name  = "rg-prod"
    subnet_name          = "snet-prod"
    virtual_network_name = "vnet-prod"
    size                 = "Standard_D2s_v3"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Premium_LRS"
  }
}
