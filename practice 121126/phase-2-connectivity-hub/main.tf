# 1. Connectivity Resource Group
resource "azurerm_resource_group" "net_rg" {
  name     = "rg-connectivity-${var.environment}-${var.location_short}-01"
  location = var.location

  tags = merge(var.common_tags, {
    Role = "Connectivity-Hub"
  })
}

# 2. Hub Virtual Network
resource "azurerm_virtual_network" "hub_vnet" {
  name                = "vnet-hub-${var.environment}-${var.location_short}-01"
  location            = azurerm_resource_group.net_rg.location
  resource_group_name = azurerm_resource_group.net_rg.name
  address_space       = [var.hub_address_space]

  tags = var.common_tags
}

# 3. Dedicated Gateway Subnet (Required for VPN / ExpressRoute Gateways)
resource "azurerm_subnet" "gateway_subnet" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.net_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [var.gateway_subnet_cidr]
}

# 4. Dedicated Azure Firewall Subnet
resource "azurerm_subnet" "firewall_subnet" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.net_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [var.firewall_subnet_cidr]
}

# 5. Dedicated Azure Bastion Subnet
resource "azurerm_subnet" "bastion_subnet" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.net_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [var.bastion_subnet_cidr]
}

# 6. Shared Services Subnet (e.g., AD DC, DNS forwarders, tools)
resource "azurerm_subnet" "shared_subnet" {
  name                 = "snet-shared-services"
  resource_group_name  = azurerm_resource_group.net_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [var.shared_subnet_cidr]
}

# 7. Network Security Group for Shared Services
resource "azurerm_network_security_group" "shared_nsg" {
  name                = "nsg-shared-services-${var.location_short}-01"
  location            = azurerm_resource_group.net_rg.location
  resource_group_name = azurerm_resource_group.net_rg.name

  security_rule {
    name                       = "Allow-VNet-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = var.common_tags
}

# Associate NSG with Shared Subnet
resource "azurerm_subnet_network_security_group_association" "shared_nsg_assoc" {
  subnet_id                 = azurerm_subnet.shared_subnet.id
  network_security_group_id = azurerm_network_security_group.shared_nsg.id
}

# 8. User Defined Route (UDR) Table for Hub Routing
resource "azurerm_route_table" "hub_rt" {
  name                = "rt-hub-${var.location_short}-01"
  location            = azurerm_resource_group.net_rg.location
  resource_group_name = azurerm_resource_group.net_rg.name

  tags = var.common_tags
}
