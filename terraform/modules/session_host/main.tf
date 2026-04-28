resource "azurerm_network_interface" "session_host_nic" {
  count               = var.session_hosts_count
  name                = "nic-sh${format("%02d", count.index + 1)}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_windows_virtual_machine" "session_host" {
  count               = var.session_hosts_count
  name                = "vm-sh${format("%02d", count.index + 1)}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size

  admin_username = var.admin_username
  admin_password = var.admin_password

  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.session_host_nic[count.index].id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  tags = var.tags

  depends_on = [
    azurerm_network_interface.session_host_nic
  ]
}

# Register session hosts with host pool
resource "azurerm_virtual_machine_extension" "register_host_pool" {
  count                      = var.session_hosts_count
  name                       = "RegisterHostPool"
  virtual_machine_id         = azurerm_windows_virtual_machine.session_host[count.index].id
  publisher                  = "Microsoft.Powershell"
  type                       = "DSC"
  type_handler_version       = "2.77"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    modulesUrl            = "https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02753.0.zip"
    configurationFunction = "Configuration.ps1\\AddSessionHost"
    properties = {
      hostPoolName             = var.host_pool_name
      registrationInfoToken    = var.host_pool_token
      aadJoin                  = false
    }
  })

  tags = var.tags

  depends_on = [
    azurerm_windows_virtual_machine.session_host
  ]
}

# Domain join extension (optional)
resource "azurerm_virtual_machine_extension" "domain_join" {
  count                      = var.domain_name != "" ? var.session_hosts_count : 0
  name                       = "DomainJoin"
  virtual_machine_id         = azurerm_windows_virtual_machine.session_host[count.index].id
  publisher                  = "Microsoft.Compute"
  type                       = "JsonADDomainExtension"
  type_handler_version       = "1.3"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    Name   = var.domain_name
    OUPath = ""
    User   = var.domain_user_upn
    Restart = true
    Options = "3"
  })

  protected_settings = jsonencode({
    Password = var.domain_password
  })

  tags = var.tags

  depends_on = [
    azurerm_virtual_machine_extension.register_host_pool
  ]
}
