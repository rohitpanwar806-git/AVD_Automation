output "vm_ids" {
  description = "IDs of the session host VMs"
  value       = azurerm_windows_virtual_machine.session_host[*].id
}

output "vm_names" {
  description = "Names of the session host VMs"
  value       = azurerm_windows_virtual_machine.session_host[*].name
}

output "private_ips" {
  description = "Private IP addresses of session host VMs"
  value       = azurerm_network_interface.session_host_nic[*].private_ip_address
}

output "nic_ids" {
  description = "IDs of the network interfaces"
  value       = azurerm_network_interface.session_host_nic[*].id
}
