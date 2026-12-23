output "storage_policy_assignment_id" {
  value       = azurerm_resource_group_policy_assignment.audit_storage_ssl.id
  description = "ID of the Storage SSL Policy Assignment"
}

output "no_pip_policy_assignment_id" {
  value       = azurerm_resource_group_policy_assignment.audit_no_nic_pip.id
  description = "ID of the No Public IP on NICs Policy Assignment"
}
