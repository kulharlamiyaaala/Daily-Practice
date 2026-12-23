module "resource_group" {
  source          = "../../child_modules/resource_group"
  resource_groups = var.resource_groups
}

module "virtual_network" {
  source     = "../../child_modules/virtual_network"
  depends_on = [module.resource_group]
  vnets      = var.vnets
}

module "subnet" {
  source     = "../../child_modules/subnet"
  depends_on = [module.virtual_network]
  subnets    = var.subnets
}

module "network_security" {
  source     = "../../child_modules/network_security"
  depends_on = [module.subnet]
  nsgs       = var.nsgs
}

module "nat_gateway" {
  source       = "../../child_modules/nat_gateway"
  depends_on   = [module.subnet]
  nat_gateways = var.nat_gateways
}

module "storage_account" {
  source           = "../../child_modules/storage_account"
  depends_on       = [module.resource_group]
  storage_accounts = var.storage_accounts
}

module "virtual_machine" {
  source     = "../../child_modules/virtual_machine"
  depends_on = [module.subnet]
  vms        = var.vms
}
