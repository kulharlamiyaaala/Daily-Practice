# ==============================================================================
# 1. Resource Group Module
# ==============================================================================
module "resource_group" {
  source   = "./modules/resource_group"
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ==============================================================================
# 2. Virtual Networks & Subnets Module (Generic Loop)
# ==============================================================================
module "vnets" {
  source   = "./modules/vnet"
  for_each = var.vnets

  vnet_name           = each.key
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = var.tags
}

# ==============================================================================
# 3. Virtual Network Peering Module (Bidirectional)
# ==============================================================================
module "vnet_peering" {
  count  = var.enable_vnet_peering ? 1 : 0
  source = "./modules/vnet_peering"

  vnet_1_name    = module.vnets["spoke-vnet"].vnet_name
  vnet_1_id      = module.vnets["spoke-vnet"].vnet_id
  vnet_1_rg_name = module.resource_group.name

  vnet_2_name    = module.vnets["hub-vnet"].vnet_name
  vnet_2_id      = module.vnets["hub-vnet"].vnet_id
  vnet_2_rg_name = module.resource_group.name

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# ==============================================================================
# 4. Azure Storage Account & Blob Container Module
# ==============================================================================
module "storage_account" {
  source = "./modules/storage_account"

  storage_account_name          = var.storage_config.name
  resource_group_name           = module.resource_group.name
  location                      = module.resource_group.location
  account_tier                  = var.storage_config.account_tier
  account_replication_type      = var.storage_config.account_replication_type
  public_network_access_enabled = var.storage_config.public_network_access_enabled
  containers                    = var.storage_config.containers
  tags                          = var.tags
}

# ==============================================================================
# 5. Private DNS Zone & VNet Links Module
# ==============================================================================
module "private_dns_zone" {
  source = "./modules/private_dns_zone"

  zone_name           = var.dns_zone_name
  resource_group_name = module.resource_group.name

  # Dynamically link all created VNets (Hub + Spoke) to this Private DNS Zone
  vnet_links = {
    for vnet_key, vnet_obj in module.vnets : "${vnet_key}-link" => {
      vnet_id              = vnet_obj.vnet_id
      registration_enabled = false
    }
  }

  tags = var.tags
}

# ==============================================================================
# 6. Private Endpoint Module (Storage Blob in Hub PE Subnet)
# ==============================================================================
module "private_endpoint" {
  source = "./modules/private_endpoint"

  private_endpoint_name = var.private_endpoint_config.name
  resource_group_name   = module.resource_group.name
  location              = module.resource_group.location
  subnet_id             = module.vnets[var.private_endpoint_config.vnet_key].subnet_ids[var.private_endpoint_config.subnet_key]
  target_resource_id    = module.storage_account.storage_account_id
  subresource_names     = var.private_endpoint_config.subresource_names
  static_private_ip     = var.private_endpoint_config.static_private_ip

  # Automatically registers Storage Private IP into the Private DNS Zone
  private_dns_zone_ids        = [module.private_dns_zone.zone_id]
  private_dns_zone_group_name = "blob-private-dns-zone-group"

  tags = var.tags

  depends_on = [module.private_dns_zone]
}

# ==============================================================================
# 7. Virtual Machine Module (Client VM in Spoke VNet)
# ==============================================================================
module "virtual_machine" {
  source = "./modules/virtual_machine"

  vm_name              = var.vm_config.name
  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  subnet_id            = module.vnets[var.vm_config.vnet_key].subnet_ids[var.vm_config.subnet_key]
  vm_size              = var.vm_config.size
  admin_username       = var.vm_config.admin_username
  admin_password       = var.vm_config.admin_password
  admin_ssh_public_key = var.vm_config.admin_ssh_public_key
  enable_public_ip     = var.vm_config.enable_public_ip
  create_nsg           = var.vm_config.create_nsg
  private_ip_address   = var.vm_config.static_private_ip
  tags                 = var.tags

  depends_on = [module.vnets]
}
