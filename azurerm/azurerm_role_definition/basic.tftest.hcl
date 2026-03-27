variables {
  location              = "eastus2"
  name                  = "test-name"
  create_resource_group = false
  resource_group_name   = "template-test-group"
  principal_id          = "test-principal-id"
  role_definition_name  = "test-role-definition-name"
  role_definition_id    = null
  scope                 = ""
  actions               = ["test-allow-action"]
  description           = "test-description"
  assignable_scopes     = []
}


run "validate" {
  command = plan
  assert {
    condition     = azurerm_role_definition.this.name == "test-name"
    error_message = "Azure role definition name is not correct"
  }
}
