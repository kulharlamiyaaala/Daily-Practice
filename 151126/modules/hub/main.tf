# Azure Hub Virtual Network
resource "azurerm_virtual_network" "hub" {
  name                = "${var.prefix}-hub-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# Subnets in Hub
resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.firewall_subnet_cidr]
}

resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.bastion_subnet_cidr]
}

resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.gateway_subnet_cidr]
}

resource "azurerm_subnet" "shared" {
  name                 = "SharedServicesSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.shared_services_subnet_cidr]
}

# Azure Firewall Public IP
resource "azurerm_public_ip" "firewall_pip" {
  name                = "${var.prefix}-hub-afw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Azure Firewall Policy
resource "azurerm_firewall_policy" "afw_policy" {
  name                = "${var.prefix}-hub-afw-policy"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  tags                = var.tags
}

# Rule collection group for Spokes Centralized Egress Inspection
resource "azurerm_firewall_policy_rule_collection_group" "rcg" {
  name               = "DefaultNetworkAndAppRuleGroup"
  firewall_policy_id = azurerm_firewall_policy.afw_policy.id
  priority           = 500

  network_rule_collection {
    name     = "SpokeToSpokeAndInternetNetworkRules"
    priority = 200
    action   = "Allow"

    rule {
      name                  = "AllowDNS"
      protocols             = ["UDP", "TCP"]
      source_addresses      = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
      destination_addresses = ["*"]
      destination_ports     = ["53"]
    }

    rule {
      name                  = "AllowNTP"
      protocols             = ["UDP"]
      source_addresses      = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
      destination_addresses = ["*"]
      destination_ports     = ["123"]
    }
  }

  application_rule_collection {
    name     = "SpokeEgressAppRules"
    priority = 300
    action   = "Allow"

    rule {
      name = "AllowOutboundHTTPS"
      protocols {
        type = "Https"
        port = 443
      }
      protocols {
        type = "Http"
        port = 80
      }
      source_addresses  = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
      destination_fqdns = [
        "*.ubuntu.com",
        "*.archive.ubuntu.com",
        "security.ubuntu.com",
        "*.microsoft.com",
        "*.azure.com",
        "*.github.com",
        "pypi.org",
        "files.pythonhosted.org"
      ]
    }
  }
}

# Azure Firewall
resource "azurerm_firewall" "hub_fw" {
  name                = "${var.prefix}-hub-afw"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  firewall_policy_id  = azurerm_firewall_policy.afw_policy.id

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall_pip.id
  }

  tags = var.tags
}

# Azure Bastion Public IP
resource "azurerm_public_ip" "bastion_pip" {
  name                = "${var.prefix}-hub-bastion-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Azure Bastion Host (Secure SSH/RDP, No Public IPs required on VMs)
resource "azurerm_bastion_host" "bastion" {
  name                = "${var.prefix}-hub-bastion"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion_pip.id
  }

  tags = var.tags
}

# VPN / ExpressRoute Gateway (Optional toggle to save Azure provision time & cost)
resource "azurerm_public_ip" "vpn_gw_pip" {
  count               = var.enable_vpn_gateway ? 1 : 0
  name                = "${var.prefix}-hub-vpngw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  count               = var.enable_vpn_gateway ? 1 : 0
  name                = "${var.prefix}-hub-vpn-gateway"
  location            = var.location
  resource_group_name = var.resource_group_name

  type     = "Vpn"
  vpn_type = "RouteBased"
  sku      = "VpnGw1"

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gw_pip[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }

  tags = var.tags
}
