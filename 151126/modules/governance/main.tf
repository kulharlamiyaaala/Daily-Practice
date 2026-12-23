# Built-in policy: Secure transfer to storage accounts should be enabled
data "azurerm_policy_definition" "storage_ssl" {
  display_name = "Secure transfer to storage accounts should be enabled"
}

# Built-in policy: Network interfaces should not have public IPs
data "azurerm_policy_definition" "no_nic_public_ip" {
  display_name = "Network interfaces should not have public IPs"
}

resource "azurerm_resource_group_policy_assignment" "audit_storage_ssl" {
  name                 = "${var.prefix}-audit-storage-ssl"
  resource_group_id    = var.scope_id
  policy_definition_id = data.azurerm_policy_definition.storage_ssl.id
  description          = "Enforces HTTPS encryption in transit for storage accounts (PCI-DSS Guardrail)"
  display_name         = "Contoso - Audit Secure Storage Transfer"
}

resource "azurerm_resource_group_policy_assignment" "audit_no_nic_pip" {
  name                 = "${var.prefix}-no-nic-pip"
  resource_group_id    = var.scope_id
  policy_definition_id = data.azurerm_policy_definition.no_nic_public_ip.id
  description          = "Enforces zero direct public IPs on workload NICs (PCI-DSS & Least Privilege Guardrail)"
  display_name         = "Contoso - Deny Direct Public IPs on Workload NICs"
}
