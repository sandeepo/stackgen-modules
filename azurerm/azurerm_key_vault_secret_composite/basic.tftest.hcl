variables {
  key_name            = "gah"
  key_vault_name      = "key-vault"
  resource_group_name = "errr-test"
  secret_name         = "test-secret"
  secret_value        = "testpassword!"
}

run "validate" {
  command = plan
  assert {
    condition     = azurerm_key_vault_secret.this.name == "test-secret"
    error_message = ""
  }
  assert {
    condition     = azurerm_key_vault_secret.this.content_type == null
    error_message = ""
  }
}
