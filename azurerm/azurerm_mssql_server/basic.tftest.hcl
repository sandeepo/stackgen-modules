#tftest.hcl
variables {
  subscription_id                              = "0000000-0000-0000-0000-000000000000"
  resource_group_name                          = "test-mssql-group-3"
  create_resource_group                        = false
  location                                     = "eastus"
  mssql_server_name                            = "test-mssql-server5cbe2e32"
  administrator_login_username                 = "mssqladmin"
  administrator_login_password                 = "P@ssw0rd!"
  mssql_database_name                          = "mydatabase"
  max_size_gb                                  = 30
  transparent_data_encryption_enabled          = null
  transparent_data_encryption_key_vault_key_id = null
}

run "basic" {
  variables {
    threat_detection_policy_state = "Disabled"
    user_managed_identities       = []
  }
  command = apply
  assert {
    condition     = azurerm_mssql_server.this.name == "test-mssql-server5cbe2e32"
    error_message = "failed to execute terraform plan for azure mssql server"
  }
}