output "workspace_id" {
  description = "ID of the workspace"
  value       = azurerm_virtual_desktop_workspace.workspace.id
}

output "workspace_name" {
  description = "Name of the workspace"
  value       = azurerm_virtual_desktop_workspace.workspace.name
}
