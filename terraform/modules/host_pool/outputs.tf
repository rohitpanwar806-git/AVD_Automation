output "host_pool_id" {
  description = "ID of the host pool"
  value       = azurerm_virtual_desktop_host_pool.host_pool.id
}

output "host_pool_name" {
  description = "Name of the host pool"
  value       = azurerm_virtual_desktop_host_pool.host_pool.name
}

output "registration_token" {
  description = "Registration token for the host pool"
  value       = azurerm_virtual_desktop_host_pool_registration_info.registration_info.token
  sensitive   = true
}
