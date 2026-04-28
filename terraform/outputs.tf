output "resource_group_name" {
  description = "Name of the created resource group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_id" {
  description = "ID of the created resource group"
  value       = azurerm_resource_group.rg.id
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.network.vnet_id
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = module.network.subnet_id
}

output "host_pool_id" {
  description = "ID of the AVD host pool"
  value       = module.host_pool.host_pool_id
}

output "host_pool_name" {
  description = "Name of the AVD host pool"
  value       = module.host_pool.host_pool_name
}

output "workspace_id" {
  description = "ID of the AVD workspace"
  value       = module.workspace.workspace_id
}

output "workspace_name" {
  description = "Name of the AVD workspace"
  value       = module.workspace.workspace_name
}

output "app_group_id" {
  description = "ID of the application group"
  value       = module.app_group.app_group_id
}

output "app_group_name" {
  description = "Name of the application group"
  value       = module.app_group.app_group_name
}

output "session_host_ids" {
  description = "IDs of the created session host VMs"
  value       = module.session_hosts.vm_ids
}

output "session_host_names" {
  description = "Names of the created session host VMs"
  value       = module.session_hosts.vm_names
}

output "session_host_private_ips" {
  description = "Private IP addresses of session host VMs"
  value       = module.session_hosts.private_ips
}
