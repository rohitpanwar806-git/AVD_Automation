output "app_group_id" {
  description = "ID of the application group"
  value       = azurerm_virtual_desktop_application_group.app_group.id
}

output "app_group_name" {
  description = "Name of the application group"
  value       = azurerm_virtual_desktop_application_group.app_group.name
}
