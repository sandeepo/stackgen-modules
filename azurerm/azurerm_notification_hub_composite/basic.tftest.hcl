variables {
  location            = "eastus"
  resource_group_name = "not-hub-resource"
  name                = "not-hub-test"
  namespace_name      = "asdasdasd"
  namespace_type      = "NotificationHub"
  sku_name            = "Free"
}

run "test" {
  command = plan
  assert {
    condition     = azurerm_notification_hub.this.name == "not-hub-test"
    error_message = "Notification Hub test did not pass."
  }
}