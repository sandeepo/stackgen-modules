variables {
  subscription_id         = "0000000-0000-0000-0000-000000000000"
  location                = "East US"
  resource_group_name     = "eet-test-template"
  create_resource_group   = "false"
  address_space           = ["10.0.0.0/16"]
  edge_zone               = null
  flow_timeout_in_minutes = null
  name                    = "example-vnet"
  dns_servers             = ["10.0.0.4", "10.0.0.5"]
  tags = {
    environment = "test"
  }
}

run "create_azure_virtual_network" {
  command = apply

  assert {
    condition     = azurerm_virtual_network.this.name == var.name
    error_message = "Virtual Network name does not match expected value"
  }

}
