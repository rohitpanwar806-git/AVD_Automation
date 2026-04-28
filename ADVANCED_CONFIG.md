# Advanced Configuration Examples

This file contains advanced configurations and examples for the AVD Terraform automation project.

## Custom RDP Properties

Configure detailed RDP behavior by modifying `custom_rdp_properties` in the host pool module:

```hcl
# Enable audio, drives, and clipboard redirection
custom_rdp_properties = "audiocapturemode:i:1;audiomode:i:0;camerastoredirect:s:*;drivestoredirect:s:*;redirectclipboard:i:1;redirectcomports:i:1;redirectprinters:i:1;redirectsmartcards:i:1;"

# Disable clipboard redirection (security hardening)
custom_rdp_properties = "redirectclipboard:i:0;redirectprinters:i:0;redirectsmartcards:i:0;"

# Minimal configuration
custom_rdp_properties = ""
```

## Using Custom Images

Instead of Azure Marketplace images, use a custom managed image:

```hcl
# In session_host module main.tf, replace source_image_reference with:

source_image_id = azurerm_image.custom_image.id
```

Create the custom image resource:

```hcl
resource "azurerm_image" "custom_image" {
  name                = "img-avd-custom"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_disk {
    os_type  = "Windows"
    os_state = "Generalized"
    managed_disk_id = azurerm_managed_disk.custom_disk.id
  }
}
```

## Enable Managed Identity

For session hosts to access Azure resources without credentials:

```hcl
# In session_host module
identity {
  type = "SystemAssigned"
}
```

## Add Custom Extensions

Run PowerShell scripts on VMs after creation:

```hcl
resource "azurerm_virtual_machine_extension" "custom_script" {
  count                      = var.session_hosts_count
  name                       = "CustomScript"
  virtual_machine_id         = azurerm_windows_virtual_machine.session_host[count.index].id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    fileUris = ["https://storage.blob.core.windows.net/scripts/install.ps1"]
  })

  protected_settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -File install.ps1"
  })
}
```

## Data Disk Configuration

Add data disks to session hosts:

```hcl
resource "azurerm_managed_disk" "data_disk" {
  count                = var.session_hosts_count
  name                 = "disk-data-sh${format("%02d", count.index + 1)}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = 128

  tags = var.tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "data_disk_attachment" {
  count              = var.session_hosts_count
  managed_disk_id    = azurerm_managed_disk.data_disk[count.index].id
  virtual_machine_id = azurerm_windows_virtual_machine.session_host[count.index].id
  lun                = 0
  caching            = "ReadWrite"
}
```

## Application Group with RemoteApp

For RemoteApp instead of desktop:

```hcl
resource "azurerm_virtual_desktop_application_group" "remoteapp_group" {
  name                         = "ag-remoteapp-${var.environment}"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  type                         = "RemoteApp"  # Changed from Desktop
  host_pool_id                 = var.host_pool_id
  friendly_name                = "RemoteApp Group - ${var.environment}"
  default_desktop_display_name = "Default RemoteApp"

  tags = var.tags
}
```

## User Assignment to Application Group

Assign Azure AD users to the application group:

```hcl
variable "user_group_id" {
  description = "Object ID of Azure AD group for AVD users"
  type        = string
}

resource "azurerm_role_assignment" "avd_user_assignment" {
  scope              = azurerm_virtual_desktop_application_group.app_group.id
  role_definition_name = "Desktop Virtualization User"
  principal_id       = var.user_group_id
}
```

## Load Balancer Configuration

Different load balancing strategies:

```hcl
# Breadth-first: Distribute connections evenly across all session hosts
load_balancer_type = "BreadthFirst"

# Depth-first: Fill one session host completely before using another
load_balancer_type = "DepthFirst"

# Persistent: Same user always connects to the same session host
load_balancer_type = "Persistent"

# Adjust maximum sessions
maximum_sessions_allowed = 10  # Default is 25
```

## Network Isolation

Create separate subnets for different resource types:

```hcl
# Gateway subnet
resource "azurerm_subnet" "gateway_subnet" {
  name                 = "subnet-gateway"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
}

# Broker subnet
resource "azurerm_subnet" "broker_subnet" {
  name                 = "subnet-broker"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.3.0/24"]
}
```

## Application Security Groups

Use ASGs for simplified network security:

```hcl
resource "azurerm_application_security_group" "session_hosts" {
  name                = "asg-session-hosts"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_interface_application_security_group_association" "session_host_asg" {
  count                         = var.session_hosts_count
  network_interface_id          = azurerm_network_interface.session_host_nic[count.index].id
  application_security_group_id = azurerm_application_security_group.session_hosts.id
}
```

## Auto-Shutdown Configuration

Enable auto-shutdown for cost savings:

```hcl
resource "azurerm_dev_test_global_vm_shutdown_schedule" "auto_shutdown" {
  count              = var.session_hosts_count
  virtual_machine_id = azurerm_windows_virtual_machine.session_host[count.index].id
  location           = var.location

  enabled       = true
  daily_recurrence_time = "1800"
  timezone             = "UTC"

  notification_settings {
    enabled = false
  }
}
```

## Monitoring and Diagnostics

Enable boot diagnostics and monitoring:

```hcl
boot_diagnostics {
  storage_account_uri = azurerm_storage_account.diagnostics.primary_blob_endpoint
}

resource "azurerm_storage_account" "diagnostics" {
  name                     = "stdiag${random_string.storage_suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}
```

## Scaling Considerations

Modify the session_hosts_count to scale:

```bash
# Scale up to 5 hosts
terraform apply -var-file="dev.tfvars" -var="session_hosts_count=5"

# Scale down to 2 hosts (run destroy first, then apply with new count)
terraform destroy -var-file="dev.tfvars"
# Edit tfvars to session_hosts_count = 2
terraform apply -var-file="dev.tfvars"
```

## Backup Strategy

For persistent user profile backups:

```hcl
resource "azurerm_backup_policy_vm" "avd_backup" {
  name                = "BackupPolicy-AVD"
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name

  backup {
    frequency = "Daily"
    time      = "03:00"
  }

  retention_daily {
    count = 30
  }
}
```

---

For more advanced configurations, refer to the [Terraform Azure Provider documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs).
