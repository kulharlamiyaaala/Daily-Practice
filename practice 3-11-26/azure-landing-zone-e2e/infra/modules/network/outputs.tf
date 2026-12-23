output "vnet_id" { value = azurerm_virtual_network.vnet.id }
output "vnet_name" { value = azurerm_virtual_network.vnet.name }
output "public_subnet_id" { value = azurerm_subnet.public_subnet.id }
output "app_subnet_id" { value = azurerm_subnet.app_subnet.id }
output "data_subnet_id" { value = azurerm_subnet.data_subnet.id }
output "load_balancer_id" { value = azurerm_lb.load_balancer.id }
output "load_balancer_ip" { value = azurerm_public_ip.lb_pip.ip_address }
output "backend_pool_id" { value = azurerm_lb_backend_address_pool.backend_pool.id }

