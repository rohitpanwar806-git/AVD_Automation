data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Network Module
module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  vnet_address_space  = var.vnet_address_space
  subnet_prefix       = var.subnet_address_prefix

  tags = var.tags
}

# Host Pool Module
module "host_pool" {
  source = "./modules/host_pool"

  resource_group_name  = azurerm_resource_group.rg.name
  location             = azurerm_resource_group.rg.location
  host_pool_name       = var.host_pool_name
  host_pool_type       = var.host_pool_type
  load_balancer_type   = var.load_balancer_type
  friendly_name        = "${var.host_pool_name} - ${var.environment}"
  custom_rdp_properties = "audiocapturemode:i:1;audiomode:i:0;camerastoredirect:s:*;drivestoredirect:s:*;redirectclipboard:i:1;redirectcomports:i:1;redirectprinters:i:1;redirectsmartcards:i:1;"
  environment          = var.environment

  tags = var.tags
}

# Workspace Module
module "workspace" {
  source = "./modules/workspace"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  workspace_name      = var.workspace_name
  friendly_name       = var.workspace_friendly_name != "" ? var.workspace_friendly_name : "${var.workspace_name} - ${var.environment}"

  tags = var.tags
}

# Application Group Module
module "app_group" {
  source = "./modules/application_group"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  app_group_name      = var.app_group_name
  host_pool_id        = module.host_pool.host_pool_id
  workspace_id        = module.workspace.workspace_id
  environment         = var.environment

  tags = var.tags
}

# Session Hosts Module
module "session_hosts" {
  source = "./modules/session_host"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  host_pool_name      = module.host_pool.host_pool_name
  host_pool_id        = module.host_pool.host_pool_id
  host_pool_token     = module.host_pool.registration_token
  session_hosts_count = var.session_hosts_count
  vm_size             = var.vm_size
  image_publisher     = var.image_publisher
  image_offer         = var.image_offer
  image_sku           = var.image_sku
  image_version       = var.image_version
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  subnet_id           = module.network.subnet_id
  environment         = var.environment
  domain_name         = var.domain_name
  domain_user_upn     = var.domain_user_upn
  domain_password     = var.domain_password

  tags = var.tags

  depends_on = [module.host_pool]
}
