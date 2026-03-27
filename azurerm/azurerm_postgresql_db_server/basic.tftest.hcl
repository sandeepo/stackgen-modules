#tftest.hcl
variables {
  subscription_id                       = "0000000-0000-0000-0000-000000000000"
  location                              = "East US"
  resource_group_name                   = "eet-test-template"
  create_resource_group                 = "false"
  postgresql_server_name                = "test-postgresql-123456"
  administrator_login                   = "postgresqladmin"
  administrator_login_password          = "P@ssw0rd!"
  postgresql_database_name              = "mydatabase"
  enable_threat_detection               = false
  email_addresses                       = []
  postgresql_configuration              = {}
  subnet_ids                            = []
  enable_active_directory_administrator = false
  ad_admin_login_name                   = null
  ad_admin_object_id                    = null
  ad_admin_tenant_id                    = null
}

run "basic" {
  command = apply
  assert {
    condition     = azurerm_postgresql_server.this.name == "test-postgresql-123456"
    error_message = "failed to execute terraform plan for azure postgresql server"
  }
}