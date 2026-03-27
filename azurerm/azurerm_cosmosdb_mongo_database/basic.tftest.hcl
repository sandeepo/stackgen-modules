#tftest.hcl
variables {
  location               = "eastus"
  subscription_id        = "0000000-0000-0000-0000-000000000000"
  create_resource_group  = "false"
  resource_group_name    = "test-cosmosdb-mongodb-group"
  cosmos_db_account_name = "test-cosmosdb-mongodb-account"
  database_name          = "test-cosmosdb-mongodb-db"
  username               = "test-cosmosdb-mongodb-username"
  password               = "test-cosmosdb-mongodb-password"
  role_name              = "test-cosmosdb-mongodb-role"
  backup = [
    {
      type                = "Periodic"
      interval_in_minutes = 240
      retention_in_hours  = 8
    }
  ]
}

run "rbac_enabled" {
  variables {
    enable_mongo_role_based_access_control = true
  }
  command = plan
  assert {
    condition     = azurerm_cosmosdb_account.this.name == "test-cosmosdb-mongodb-account"
    error_message = "failed to execute terraform plan with RBAC enabled for mongodb"
  }
}

run "rbac_disabled" {
  variables {
    enable_mongo_role_based_access_control = false
  }
  command = plan
  assert {
    condition     = azurerm_cosmosdb_account.this.name == "test-cosmosdb-mongodb-account"
    error_message = "failed to execute terraform plan with RBAC disabled for mongodb"
  }
}

run "create_resource_group_disabled" {
  variables {
    create_resource_group = false
  }
  command = plan
  assert {
    condition     = azurerm_cosmosdb_account.this.name == "test-cosmosdb-mongodb-account"
    error_message = "failed to execute terraform plan with create resource group disabled"
  }
}

run "create_resource_group_enabled" {
  variables {
    create_resource_group = true
  }
  command = plan
  assert {
    condition     = azurerm_cosmosdb_account.this.name == "test-cosmosdb-mongodb-account"
    error_message = "failed to execute terraform plan with create resource group enabled"
  }
}
