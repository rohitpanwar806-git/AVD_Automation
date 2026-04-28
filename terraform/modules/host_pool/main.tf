resource "azurerm_virtual_desktop_host_pool" "host_pool" {
  name                      = "hp-${var.host_pool_name}-${var.environment}"
  resource_group_name       = var.resource_group_name
  location                  = var.location
  type                      = var.host_pool_type
  load_balancer_type        = var.load_balancer_type
  friendly_name             = var.friendly_name
  custom_rdp_properties     = var.custom_rdp_properties
  validate_environment      = true
  maximum_sessions_allowed  = 25
  start_vm_on_connect       = false
  preferred_app_group_type  = "Desktop"

  tags = var.tags
}

resource "time_rotating" "registration_token_lifetime" {
  rotation_days = 7
}

resource "azurerm_virtual_desktop_host_pool_registration_info" "registration_info" {
  hostpool_id     = azurerm_virtual_desktop_host_pool.host_pool.id
  expiration_date = time_rotating.registration_token_lifetime.rotation_rfc3339
}
