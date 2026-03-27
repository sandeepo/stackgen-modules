variables {
  subscription_id       = "0000000-0000-0000-0000-000000000000"
  location              = "East US"
  resource_group_name   = "eet-test-template"
  create_resource_group = "false"
  name                  = "test-vm"
  size                  = "Standard_D2s_v3"
  admin_username        = "adminuser"
  admin_password        = "Admin@123Secure!"
  # Network Interface Configuration
  subnet_id                     = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/eet-test-template/providers/Microsoft.Network/virtualNetworks/vnet-test-2/subnets/default2"
  private_ip_address_allocation = "Dynamic" # or "Static"
  private_ip_address            = null
  network_interface_ids         = []

  # OS Disk Configuration
  caching              = "ReadWrite"
  storage_account_type = "Standard_LRS"

  # Source Image Reference
  publisher  = "Canonical"
  offer      = "UbuntuServer"
  sku        = "18.04-LTS"
  os_version = "latest"

  # Authentication
  admin_ssh_key                   = "~/.ssh/azure_vm_key.pub"
  disable_password_authentication = false


  # Identity Configuration
  identity_ids = []

  # Optional Configuration with Default Values
  allow_extension_operations                             = true
  availability_set_id                                    = null
  bypass_platform_safety_checks_on_user_schedule_enabled = false
  capacity_reservation_group_id                          = null
  custom_data                                            = null
  encryption_at_host_enabled                             = false
  eviction_policy                                        = null
  max_bid_price                                          = null
  patch_assessment_mode                                  = "ImageDefault"
  patch_mode                                             = "ImageDefault"
  priority                                               = "Regular"
  provision_vm_agent                                     = true
  proximity_placement_group_id                           = null
  reboot_setting                                         = null
  source_image_id                                        = null
  secure_boot_enabled                                    = false

  # Additional Settings
  tags                              = {}
  user_data                         = null
  vm_agent_platform_updates_enabled = true
  vtpm_enabled                      = false
  zone                              = null


}

run "validate_virtual_machine" {
  command = apply
  assert {
    condition     = azurerm_linux_virtual_machine.this.name == "test-vm"
    error_message = "The VM name does not match the expected name 'test-vm'."
  }

  assert {
    condition     = azurerm_linux_virtual_machine.this.size == "Standard_D2s_v3"
    error_message = "The VM size is not set to 'Standard_D2s_v3'."
  }

  assert {
    condition     = length(azurerm_linux_virtual_machine.this.network_interface_ids) > 0
    error_message = "No network interfaces attached to the virtual machine."
  }
}

