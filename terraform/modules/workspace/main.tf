resource "azurerm_virtual_desktop_workspace" "workspace" {
  name                = "ws-${var.workspace_name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  friendly_name       = var.friendly_name

  tags = var.tags
}
