# Main configuration file for environment deployment
# This file orchestrates the root modules

terraform {
  required_version = ">= 1.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    virtual_machine {
      delete_os_disk_on_deletion    = true
      graceful_shutdown             = true
      skip_shutdown_and_force_delete = false
    }
  }

  skip_provider_registration = false
}

# Call the root module
module "avd" {
  source = "../../"

  environment         = var.environment
  resource_group_name = var.resource_group_name
  location            = var.location
  host_pool_name      = var.host_pool_name
  workspace_name      = var.workspace_name
  app_group_name      = var.app_group_name
  session_hosts_count = var.session_hosts_count
  vm_size             = var.vm_size
  image_publisher     = var.image_publisher
  image_offer         = var.image_offer
  image_sku           = var.image_sku
  image_version       = var.image_version
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  domain_name         = var.domain_name
  domain_user_upn     = var.domain_user_upn
  domain_password     = var.domain_password
  tags                = var.tags
}

output "resource_group_name" {
  value       = module.avd.resource_group_name
  description = "The name of the resource group"
}

output "host_pool_name" {
  value       = module.avd.host_pool_name
  description = "The name of the host pool"
}

output "workspace_name" {
  value       = module.avd.workspace_name
  description = "The name of the workspace"
}

output "session_host_names" {
  value       = module.avd.session_host_names
  description = "The names of the session host VMs"
}
