resource "azurerm_network_interface" "this" {
  count = var.subnet_id != "" ? 1 : 0

  location            = var.location
  name                = "${var.name}-nic"
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "IPConfiguration"
    subnet_id                     = var.subnet_id
    primary                       = true
    private_ip_address_allocation = var.private_ip_address_allocation
    private_ip_address            = var.private_ip_address_allocation == "Static" ? var.private_ip_address : null
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  admin_username        = var.admin_username
  location              = var.location
  name                  = var.name
  network_interface_ids = concat(coalesce(azurerm_network_interface.this[*].id, []), coalesce(var.network_interface_ids, []))
  resource_group_name   = var.resource_group_name
  size                  = var.size

  os_disk {
    caching              = var.caching
    storage_account_type = var.storage_account_type
  }
  source_image_reference {
    publisher = var.publisher
    offer     = var.offer
    sku       = var.sku
    version   = var.os_version
  }


  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_key != "" ? [1] : []
    content {
      username   = var.admin_username
      public_key = file(var.admin_ssh_key)
    }
  }

  identity {
    type         = length(var.identity_ids) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
    identity_ids = length(var.identity_ids) > 0 ? var.identity_ids : null
  }

  admin_password                                         = var.admin_password
  allow_extension_operations                             = var.allow_extension_operations
  availability_set_id                                    = var.availability_set_id
  bypass_platform_safety_checks_on_user_schedule_enabled = var.bypass_platform_safety_checks_on_user_schedule_enabled
  capacity_reservation_group_id                          = var.capacity_reservation_group_id == "" ? null : var.capacity_reservation_group_id
  custom_data                                            = var.custom_data == "" ? null : var.custom_data
  disable_password_authentication                        = var.disable_password_authentication
  encryption_at_host_enabled                             = var.encryption_at_host_enabled
  eviction_policy                                        = var.priority == "spot" ? var.eviction_policy : null
  max_bid_price                                          = var.max_bid_price
  patch_assessment_mode                                  = var.patch_assessment_mode
  patch_mode                                             = var.patch_mode
  priority                                               = var.priority
  provision_vm_agent                                     = var.provision_vm_agent
  proximity_placement_group_id                           = var.proximity_placement_group_id
  reboot_setting                                         = var.reboot_setting
  source_image_id                                        = var.source_image_id
  secure_boot_enabled                                    = var.secure_boot_enabled
  tags                                                   = var.tags
  user_data                                              = var.user_data
  vm_agent_platform_updates_enabled                      = var.vm_agent_platform_updates_enabled
  vtpm_enabled                                           = var.vtpm_enabled
  zone                                                   = var.zone
}
