# Associate Microsoft Defender for Cloud with Central Log Analytics
resource "azurerm_security_center_workspace" "defender_workspace" {
  count        = var.enable_defender_for_cloud ? 1 : 0
  scope        = "/subscriptions/${var.subscription_id}"
  workspace_id = var.log_analytics_workspace_id
}

# Microsoft Defender for Cloud pricing tiers (Virtual Machines, Storage, SQL, Key Vault)
locals {
  defender_resource_types = [
    "VirtualMachines",
    "StorageAccounts",
    "KeyVaults",
    "SqlServers",
    "Arm",
    "Dns"
  ]
}

resource "azurerm_security_center_subscription_pricing" "defender_tiers" {
  for_each      = var.enable_defender_for_cloud ? toset(local.defender_resource_types) : []
  tier          = "Standard"
  resource_type = each.key
}

# Subscription Policy: Audit VMs without disaster recovery (ASR / Azure Site Recovery)
resource "azurerm_subscription_policy_assignment" "audit_vm_disaster_recovery" {
  name                 = "audit-vm-disaster-recovery"
  subscription_id      = "/subscriptions/${var.subscription_id}"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0013e0e7-8304-4614-a93e-2f9ca23ef339"
  description          = "Audits VMs configured without disaster recovery configured via Azure Site Recovery"
  display_name         = "Audit virtual machines without disaster recovery configured"
}

