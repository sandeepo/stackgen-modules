variables {
  subscription_id                 = "0000000-0000-0000-0000-000000000000"
  create_resource_group           = "false"
  location                        = "East US"
  resource_group_name             = "eet-test-template"
  name                            = "default2"
  address_prefixes                = ["10.0.3.0/24"]
  virtual_network_name            = "example-vnet"
  default_outbound_access_enabled = null
  service_endpoint_policy_ids     = null
  service_endpoints               = null
  network_security_group_id       = ""
  delegations = [
    {
      delegation_name = "example-delegation"
      service_name    = "Microsoft.ApiManagement/service"
      service_actions = ["Microsoft.Network/networkinterfaces/*"]
    }
  ]
}


run "validate" {
  command = apply
  assert {
    condition     = azurerm_subnet.this.id != null
    error_message = "Subnet not found"
  }
}
