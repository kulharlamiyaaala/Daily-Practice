resource "azurerm_resource_group" "hub" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Hub Virtual Network (10.0.0.0/16)
resource "azurerm_virtual_network" "hub" {
  name                = var.hub_vnet_name
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  address_space       = var.hub_address_space
  tags                = var.tags
}

# Subnet: AzureFirewallSubnet
resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.firewall_subnet_prefix]
}

# Subnet: AzureBastionSubnet
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.bastion_subnet_prefix]
}

# Subnet: GatewaySubnet (10.0.2.0/24)
resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.gateway_subnet_prefix]
}

# Subnet: Management Subnet (10.0.0.0/24)
resource "azurerm_subnet" "management" {
  name                 = "snet-management"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.management_subnet_prefix]
}

# ==============================================================================
# Azure Firewall / NVA
# ==============================================================================

resource "azurerm_public_ip" "firewall" {
  name                = "pip-hub-firewall"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall_policy" "hub_fw_policy" {
  name                = "afwp-hub-central"
  resource_group_name = azurerm_resource_group.hub.name
  location            = azurerm_resource_group.hub.location
  sku                 = "Standard"
  tags                = var.tags

  dns {
    proxy_enabled = true
  }

  threat_intelligence_mode = "Alert"
}

resource "azurerm_firewall" "hub_firewall" {
  name                = "afw-hub-central"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  firewall_policy_id  = azurerm_firewall_policy.hub_fw_policy.id
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }
}

# Firewall Rule Collections (Network & Application rules)
resource "azurerm_firewall_policy_rule_collection_group" "standard_rules" {
  name               = "fw-rule-collection-group-default"
  firewall_policy_id = azurerm_firewall_policy.hub_fw_policy.id
  priority           = 1000

  network_rule_collection {
    name     = "nrc-allow-inter-spoke"
    priority = 1100
    action   = "Allow"

    rule {
      name                  = "allow-spoke-prod-to-spoke-dev"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.1.0.0/16"]
      destination_addresses = ["10.2.0.0/16"]
      destination_ports     = ["80", "443", "8080", "1433"]
    }

    rule {
      name                  = "allow-onprem-to-spokes"
      protocols             = ["TCP", "UDP", "ICMP"]
      source_addresses      = var.onprem_address_spaces
      destination_addresses = ["10.1.0.0/16", "10.2.0.0/16", "10.0.0.0/24"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "allow-dns"
      protocols             = ["UDP", "TCP"]
      source_addresses      = ["10.0.0.0/16", "10.1.0.0/16", "10.2.0.0/16"]
      destination_addresses = ["*"]
      destination_ports     = ["53"]
    }
  }

  application_rule_collection {
    name     = "arc-allow-outbound-web"
    priority = 1200
    action   = "Allow"

    rule {
      name = "allow-spokes-to-internet"
      protocols {
        type = "Https"
        port = 443
      }
      protocols {
        type = "Http"
        port = 80
      }
      source_addresses  = ["10.1.0.0/16", "10.2.0.0/16", "10.0.0.0/24"]
      destination_fqdns = ["*.microsoft.com", "*.azure.com", "*.windowsupdate.com", "*.ubuntu.com"]
    }
  }
}

# ==============================================================================
# Azure Bastion Host (PaaS)
# ==============================================================================

resource "azurerm_public_ip" "bastion" {
  count               = var.enable_bastion ? 1 : 0
  name                = "pip-hub-bastion"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_bastion_host" "bastion" {
  count               = var.enable_bastion ? 1 : 0
  name                = "bas-hub-central"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  sku                 = "Standard"
  copy_paste_enabled  = true
  file_copy_enabled   = true
  tags                = var.tags

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
}

# ==============================================================================
# Virtual Network Gateway (VPN Site-to-Site) & ExpressRoute Gateway
# ==============================================================================

# Public IP for VPN Gateway
resource "azurerm_public_ip" "vpn_gw" {
  count               = var.enable_vpn_gateway ? 1 : 0
  name                = "pip-hub-vpngw"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# VPN Gateway (Virtual Network Gateway)
resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  count               = var.enable_vpn_gateway ? 1 : 0
  name                = "vgw-hub-vpn"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  active_active       = false
  bgp_enabled         = false
  sku                 = "VpnGw2"
  tags                = var.tags

  ip_configuration {
    name                          = "vpn-gw-ipconfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gw[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }
}

# Local Network Gateway (representing On-prem Customer Edge Router)
resource "azurerm_local_network_gateway" "onprem_router" {
  count               = var.enable_vpn_gateway ? 1 : 0
  name                = "lgw-onprem-ce-router"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  gateway_address     = var.onprem_gateway_ip
  address_space       = var.onprem_address_spaces
  tags                = var.tags
}

# Site-to-Site VPN IPsec Connection
resource "azurerm_virtual_network_gateway_connection" "s2s_vpn" {
  count                      = var.enable_vpn_gateway ? 1 : 0
  name                       = "conn-hub-to-onprem-ipsec"
  location                   = azurerm_resource_group.hub.location
  resource_group_name        = azurerm_resource_group.hub.name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.vpn_gateway[0].id
  local_network_gateway_id   = azurerm_local_network_gateway.onprem_router[0].id
  shared_key                 = var.vpn_shared_key
  tags                       = var.tags
}

# Public IP for ExpressRoute Gateway
resource "azurerm_public_ip" "er_gw" {
  count               = var.enable_expressroute_gateway ? 1 : 0
  name                = "pip-hub-ergw"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# ExpressRoute Virtual Network Gateway
resource "azurerm_virtual_network_gateway" "er_gateway" {
  count               = var.enable_expressroute_gateway ? 1 : 0
  name                = "vgw-hub-expressroute"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  type                = "ExpressRoute"
  sku                 = "Standard"
  tags                = var.tags

  ip_configuration {
    name                          = "er-gw-ipconfig"
    public_ip_address_id          = azurerm_public_ip.er_gw[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }
}

# ExpressRoute Circuit (Dedicated Private Connection)
resource "azurerm_express_route_circuit" "er_circuit" {
  count                 = var.enable_expressroute_gateway ? 1 : 0
  name                  = "erc-hub-onprem-private"
  location              = azurerm_resource_group.hub.location
  resource_group_name   = azurerm_resource_group.hub.name
  service_provider_name = "Equinix"
  peering_location      = "Silicon Valley"
  bandwidth_in_mbps     = 1000

  sku {
    tier   = "Standard"
    family = "MeteredData"
  }

  tags = var.tags
}

# ExpressRoute Circuit Gateway Connection
resource "azurerm_virtual_network_gateway_connection" "er_connection" {
  count                      = var.enable_expressroute_gateway ? 1 : 0
  name                       = "conn-hub-to-expressroute"
  location                   = azurerm_resource_group.hub.location
  resource_group_name        = azurerm_resource_group.hub.name
  type                       = "ExpressRoute"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.er_gateway[0].id
  express_route_circuit_id   = azurerm_express_route_circuit.er_circuit[0].id
  tags                       = var.tags
}

# ==============================================================================
# Management Subnet & Jump Box (Optional / Secure Management)
# ==============================================================================

resource "azurerm_network_security_group" "management_nsg" {
  name                = "nsg-hub-management"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-Bastion-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["3389", "22"]
    source_address_prefix      = var.bastion_subnet_prefix
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-Direct-Internet-Inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "mgmt_assoc" {
  subnet_id                 = azurerm_subnet.management.id
  network_security_group_id = azurerm_network_security_group.management_nsg.id
}

resource "azurerm_network_interface" "jumpbox_nic" {
  name                = "nic-hub-jumpbox"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.management.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_windows_virtual_machine" "jumpbox" {
  name                = "vm-hub-jumpbox"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  size                = "Standard_B2ms"
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.jumpbox_nic.id
  ]
  tags = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

# ==============================================================================
# Azure DNS & Private DNS Zones
# ==============================================================================

locals {
  private_dns_zones = [
    "privatelink.blob.core.windows.net",
    "privatelink.database.windows.net",
    "privatelink.vaultcore.azure.net"
  ]
}

resource "azurerm_private_dns_zone" "zones" {
  for_each            = toset(local.private_dns_zones)
  name                = each.value
  resource_group_name = azurerm_resource_group.hub.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub_links" {
  for_each              = azurerm_private_dns_zone.zones
  name                  = "link-hub-${each.key}"
  resource_group_name   = azurerm_resource_group.hub.name
  private_dns_zone_name = each.value.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = false
  tags                  = var.tags
}

# ==============================================================================
# Gateway Subnet Route Table (Ingress inspection via Firewall)
# ==============================================================================

resource "azurerm_route_table" "gateway_rt" {
  name                          = "rt-hub-gateway"
  location                      = azurerm_resource_group.hub.location
  resource_group_name           = azurerm_resource_group.hub.name
  bgp_route_propagation_enabled = true
  tags                          = var.tags

  route {
    name                   = "route-to-spoke-prod"
    address_prefix         = "10.1.0.0/16"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.hub_firewall.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "route-to-spoke-dev"
    address_prefix         = "10.2.0.0/16"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.hub_firewall.ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "gateway_rt_assoc" {
  subnet_id      = azurerm_subnet.gateway.id
  route_table_id = azurerm_route_table.gateway_rt.id
}

