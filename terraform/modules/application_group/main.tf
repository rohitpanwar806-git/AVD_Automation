resource "azurerm_virtual_desktop_application_group" "app_group" {
  name                         = "ag-${var.app_group_name}-${var.environment}"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  type                         = "Desktop"
  host_pool_id                 = var.host_pool_id
  friendly_name                = "${var.app_group_name} - ${var.environment}"
  default_desktop_display_name = "Default Desktop"

  tags = var.tags
}

resource "azurerm_virtual_desktop_workspace_application_group_association" "workspace_app_group" {
  workspace_id         = var.workspace_id
  application_group_id = azurerm_virtual_desktop_application_group.app_group.id
}
