variables {
  location                = "eastus"
  name                    = "tftest-servicebus-topic"
  resource_group_name     = "defaultresourcegroup-eus"
  tags                    = {}
  servicebus_namespace_id = null
}

run "validate_azurerm_servicebus_namespace_will_be_created_if_not_provided" {
  command = plan
  assert {
    condition     = length(azurerm_servicebus_namespace.this) > 0
    error_message = "Expected at least one azurerm_servicebus_namespace resource to be created, but none were found."
  }
}