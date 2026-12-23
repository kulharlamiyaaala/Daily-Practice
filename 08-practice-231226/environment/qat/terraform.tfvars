resource_groups = {
  rg1 = {
    name     = "rg-qat"
    location = "eastus"
  }
}

vnets = {
  vnet1 = {
    name                = "vnet-qat"
    address_space       = ["10.20.0.0/16"]
    location            = "eastus"
    resource_group_name = "rg-qat"
  }
}

subnets = {
  subnet1 = {
    name                 = "snet-qat"
    resource_group_name  = "rg-qat"
    virtual_network_name = "vnet-qat"
    address_prefixes     = ["10.20.1.0/24"]
  }
}

nsgs = {
  nsg1 = {
    name                 = "nsg-qat"
    location             = "eastus"
    resource_group_name  = "rg-qat"
    subnet_name          = "snet-qat"
    virtual_network_name = "vnet-qat"
  }
}

nat_gateways = {
  nat1 = {
    name                 = "nat-qat"
    location             = "eastus"
    resource_group_name  = "rg-qat"
    subnet_name          = "snet-qat"
    virtual_network_name = "vnet-qat"
  }
}

storage_accounts = {
  sa1 = {
    name                = "stqattfstate01"
    resource_group_name = "rg-qat"
    location            = "eastus"
    container_name      = "tfstate"
  }
}

vms = {
  vm1 = {
    name                 = "qat-vm-01"
    os_type              = "linux"
    location             = "eastus"
    resource_group_name  = "rg-qat"
    subnet_name          = "snet-qat"
    virtual_network_name = "vnet-qat"
    size                 = "Standard_B2s"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Standard_LRS"
  }
  vm2 = {
    name                 = "qat-vm-02"
    os_type              = "windows"
    location             = "eastus"
    resource_group_name  = "rg-qat"
    subnet_name          = "snet-qat"
    virtual_network_name = "vnet-qat"
    size                 = "Standard_B2s"
    admin_username       = "azureuser"
    admin_password       = "ChangeMe@12345!"
    os_disk_type         = "Standard_LRS"
  }
}
