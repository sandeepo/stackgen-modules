#tftest.hcl
variables {
  subscription_id       = "0000000-0000-0000-0000-000000000000"
  location              = "East US"
  resource_group_name   = "errr-test-template"
  create_resource_group = "false"
  name                  = "example-avset" # Name of the availability set


  # Optional variables with default values
  managed                      = true # Managed availability set (recommended)
  platform_fault_domain_count  = 2    # Default for most Azure regions
  platform_update_domain_count = 5    # Default for most Azure regions
  proximity_placement_group_id = null # Default to no proximity placement group

  # Optional tags
  tags = {}
}

run "basic" {
  command = apply
  assert {
    condition     = azurerm_availability_set.this.name == var.name
    error_message = "failed to execute terraform apply with basic settings"
  }
}
