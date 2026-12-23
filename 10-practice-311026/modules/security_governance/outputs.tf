output "defender_workspace_id" {
  description = "Defender for Cloud linked workspace ID"
  value       = var.enable_defender_for_cloud ? azurerm_security_center_workspace.defender_workspace[0].id : null
}

