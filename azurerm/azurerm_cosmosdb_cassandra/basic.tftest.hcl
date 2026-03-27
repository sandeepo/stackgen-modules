#tftest.hcl
variables {
  subscription_id               = "0000000-0000-0000-0000-000000000000"
  create_resource_group         = "false"
  location                      = "East US"
  resource_group_name           = "cosmos-cassandra-test-rg"
  cassandra_keyspace_name       = "keyspace1"
  cassandra_table_name          = "table1"
  consistency_level             = "Session"
  enable_automatic_failover     = true
  failover_region               = "West US"
  max_throughput                = 1000
  user_managed_identities       = ["/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/errr-test-2/providers/Microsoft.ManagedIdentity/userAssignedIdentities/dummy-uami"]
  public_network_access_enabled = true
  allowed_ip_ranges = [
    "223.190.105.232/32",
    "223.190.105.230/32",
    "223.190.105.234/32"
  ]
  allowed_subnet_ids = [
    "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/errr-test-2/providers/Microsoft.Network/virtualNetworks/vnet-test-1/subnets/default"
  ]

  columns = [
    {
      name = "name"
      type = "VARCHAR"
    },
    {
      name = "employeeid"
      type = "DOUBLE"
    }
  ]
  cluster_key = [
    {
      name     = "employeeid"
      order_by = "Asc"
    }
  ]
  partition_key = [
    "name"
  ]
  capabilities = []
  backup = [
    {
      type                = "Periodic"
      interval_in_minutes = 240
      retention_in_hours  = 8
    }
  ]
  log_analytics_workspace_id = ""
}

run "basic" {
  command = plan
  assert {
    condition     = azurerm_cosmosdb_cassandra_table.this.name == "table1"
    error_message = "failed to execute terraform plan with basic settings"
  }
}