output "web_app_id" { value = azurerm_linux_web_app.web_app.id }
output "web_app_name" { value = azurerm_linux_web_app.web_app.name }
output "web_app_default_hostname" { value = azurerm_linux_web_app.web_app.default_hostname }
output "web_app_identity_principal_id" { value = azurerm_linux_web_app.web_app.identity[0].principal_id }
output "function_app_name" { value = azurerm_linux_function_app.func_app.name }
output "function_app_default_hostname" { value = azurerm_linux_function_app.func_app.default_hostname }
output "vm_private_ip" { value = azurerm_network_interface.vm_nic.private_ip_address }

