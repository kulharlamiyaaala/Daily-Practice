terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.116.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0.5"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5.1"
    }
  }
}

provider "azurerm" {
  features {}
}

# -----------------------------------------------------------------------------
# 1. Resource Group
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.azure_location

  tags = {
    Enterprise  = "Rajesh Cements Ltd"
    Platform    = "SCADA Condition Monitoring & Logistics"
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# 2. Virtual Network & Subnet
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-rajesh-cements"
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "workload_subnet" {
  name                 = "snet-rajesh-cements-workload"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = var.subnet_address_prefix
}

# -----------------------------------------------------------------------------
# 3. Auto-Generated SSH Key Pair
# -----------------------------------------------------------------------------
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.ssh_key.private_key_pem
  filename        = "${path.module}/rajesh_cements_rsa.pem"
  file_permission = "0600"
}

# -----------------------------------------------------------------------------
# 4. Network Security Groups (NSGs) for 3 Tiers
# -----------------------------------------------------------------------------

# NSG 1: Database Tier (Port 5432 restricted to VNet, Port 22 SSH)
resource "azurerm_network_security_group" "nsg_db" {
  name                = "nsg-rajesh-cements-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-Postgres-From-Subnet"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "10.0.0.0/16"
    destination_address_prefix = "*"
  }
}

# NSG 2: Backend Tier (Port 8000 Query, Port 8001 Ingest, Port 22 SSH)
resource "azurerm_network_security_group" "nsg_backend" {
  name                = "nsg-rajesh-cements-backend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP-Port80"
    priority                   = 1005
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-FastAPI-Query-Port8000"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8000"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-FastAPI-Ingest-Port8001"
    priority                   = 1020
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8001"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# NSG 3: Frontend Tier (Port 80 HTTP, Port 443 HTTPS, Port 22 SSH)
resource "azurerm_network_security_group" "nsg_frontend" {
  name                = "nsg-rajesh-cements-frontend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP-Port80"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# -----------------------------------------------------------------------------
# 5. Static Public IPs
# -----------------------------------------------------------------------------
resource "azurerm_public_ip" "pip_db" {
  name                = "pip-rajesh-cements-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_public_ip" "pip_backend" {
  name                = "pip-rajesh-cements-backend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_public_ip" "pip_frontend" {
  name                = "pip-rajesh-cements-frontend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# -----------------------------------------------------------------------------
# 6. Network Interfaces (NICs) with Static Private IPs
# -----------------------------------------------------------------------------
resource "azurerm_network_interface" "nic_db" {
  name                = "nic-rajesh-cements-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workload_subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.10"
    public_ip_address_id          = azurerm_public_ip.pip_db.id
  }
}

resource "azurerm_network_interface" "nic_backend" {
  name                = "nic-rajesh-cements-backend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workload_subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.11"
    public_ip_address_id          = azurerm_public_ip.pip_backend.id
  }
}

resource "azurerm_network_interface" "nic_frontend" {
  name                = "nic-rajesh-cements-frontend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workload_subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.12"
    public_ip_address_id          = azurerm_public_ip.pip_frontend.id
  }
}

# Associate NICs with their respective NSGs
resource "azurerm_network_interface_security_group_association" "assoc_db" {
  network_interface_id      = azurerm_network_interface.nic_db.id
  network_security_group_id = azurerm_network_security_group.nsg_db.id
}

resource "azurerm_network_interface_security_group_association" "assoc_backend" {
  network_interface_id      = azurerm_network_interface.nic_backend.id
  network_security_group_id = azurerm_network_security_group.nsg_backend.id
}

resource "azurerm_network_interface_security_group_association" "assoc_frontend" {
  network_interface_id      = azurerm_network_interface.nic_frontend.id
  network_security_group_id = azurerm_network_security_group.nsg_frontend.id
}

# -----------------------------------------------------------------------------
# 7. Ubuntu Linux Virtual Machines (3 Tiers)
# -----------------------------------------------------------------------------

# VM 1: Database Tier (PostgreSQL 16)
resource "azurerm_linux_virtual_machine" "vm_db" {
  name                = "vm-rajesh-cements-db"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.db_vm_size
  admin_username      = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.nic_db.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.ssh_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 64
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = filebase64("${path.module}/scripts/setup-db.sh")
}

# VM 2: Backend Tier (Dual FastAPI Microservices)
resource "azurerm_linux_virtual_machine" "vm_backend" {
  name                = "vm-rajesh-cements-backend"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.backend_vm_size
  admin_username      = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.nic_backend.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.ssh_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = filebase64("${path.module}/scripts/setup-backend.sh")

  depends_on = [azurerm_linux_virtual_machine.vm_db]
}

# VM 3: Frontend Tier (Optional dedicated VM if regional vCPU quota > 4)
# Note: In constrained regions, Nginx Frontend runs on Port 80 of Backend VM.
# resource "azurerm_linux_virtual_machine" "vm_frontend" {
#   name                = "vm-rajesh-cements-frontend"
#   ...
# }
