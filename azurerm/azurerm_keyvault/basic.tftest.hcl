variables {
  location            = "eastus"
  key_vault_name      = "test-key-vault"
  resource_group_name = "defaultresourcegroup-eus"

}

run "validate" {
  command = plan
  assert {
    condition     = azurerm_key_vault.this.name == "test-key-vault"
    error_message = ""
  }
}

run "validate_provided_resource_group_name" {
  command = plan
  assert {
    condition     = azurerm_key_vault.this.resource_group_name == "defaultresourcegroup-eus"
    error_message = ""
  }
}