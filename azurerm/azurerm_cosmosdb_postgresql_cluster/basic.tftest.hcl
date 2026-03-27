#tftest.hcl
variables {
  subscription_id              = "0000000-0000-0000-0000-000000000000"
  create_resource_group        = "false"
  location                     = "West US 2"
  resource_group_name          = "cosmos-pgsql-test-rg"
  pgsql_cluster_name           = "cosmos-pgsql-test"
  administrator_login_password = "fagfsgaER@1234!"
}

run "basic" {
  command = apply
  assert {
    condition     = azurerm_cosmosdb_postgresql_cluster.this.name == "cosmos-pgsql-test"
    error_message = "failed to execute terraform apply with basic settings"
  }
}

run "ip_enabled" {
  variables {
    enable_firewall = true
    start_ip        = "9.0.0.0"
    end_ip          = "10.0.0.0"
  }
  command = apply
  assert {
    condition     = azurerm_cosmosdb_postgresql_cluster.this.name == "cosmos-pgsql-test"
    error_message = "failed to execute terraform apply with ip enabled firewall settings"
  }
}