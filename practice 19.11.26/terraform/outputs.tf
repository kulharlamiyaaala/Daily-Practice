output "frontend_public_url" {
  description = "Public URL to access the Rajesh Cements React 19 Dashboard"
  value       = "http://${azurerm_public_ip.pip_backend.ip_address}"
}

output "frontend_public_ip" {
  description = "Public IP of the Frontend Dashboard (served via Port 80)"
  value       = azurerm_public_ip.pip_backend.ip_address
}

output "backend_query_api_url" {
  description = "Public URL for the Query Microservice (FastAPI Port 8000)"
  value       = "http://${azurerm_public_ip.pip_backend.ip_address}:8000"
}

output "backend_ingest_api_url" {
  description = "Public URL for the Ingestion Microservice (FastAPI Port 8001)"
  value       = "http://${azurerm_public_ip.pip_backend.ip_address}:8001"
}

output "backend_private_ip" {
  description = "Internal Private IP of the Backend VM"
  value       = azurerm_network_interface.nic_backend.ip_configuration[0].private_ip_address
}

output "database_private_ip" {
  description = "Internal Private IP of the PostgreSQL Database VM"
  value       = azurerm_network_interface.nic_db.ip_configuration[0].private_ip_address
}

output "ssh_private_key_path" {
  description = "Local path to the auto-generated private key for SSH access"
  value       = local_sensitive_file.private_key.filename
}

output "ssh_connection_commands" {
  description = "SSH quick connection strings"
  value = {
    frontend = "ssh -i ${local_sensitive_file.private_key.filename} ${var.admin_username}@${azurerm_public_ip.pip_frontend.ip_address}"
    backend  = "ssh -i ${local_sensitive_file.private_key.filename} ${var.admin_username}@${azurerm_public_ip.pip_backend.ip_address}"
    database = "ssh -i ${local_sensitive_file.private_key.filename} ${var.admin_username}@${azurerm_public_ip.pip_db.ip_address}"
  }
}
