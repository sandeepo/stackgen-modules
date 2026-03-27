variables {
  name                    = "test"
  resource_group_name     = "example-resources"
  location                = "eastus"
  automation_account_name = "account1"
  automation_account_sku  = "Free"
  content_embedded        = "configuration test {}"
}

run "validate" {
  command = plan
  assert {
    condition     = azurerm_automation_dsc_configuration.this.resource_group_name == "example-resources"
    error_message = "failed to execute plan for automation dsc configuration"
  }
}