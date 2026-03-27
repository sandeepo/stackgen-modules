#tftest.hcl
variables {
  subscription_id               = "0000000-0000-0000-0000-000000000000"
  create_resource_group         = "false"
  location                      = "West US 2"
  resource_group_name           = "test-nosql"
  nosql_db_name                 = "ns-db1"
  container_name                = "ns-container"
  partition_key_path            = "/partitionKey"
  consistency_level             = "Session"
  enable_automatic_failover     = true
  failover_region               = "West US"
  max_throughput                = 1000
  unique_keys_list              = ["/uniqueKey"]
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
  command = apply
  assert {
    condition     = azurerm_cosmosdb_account.this.name == "ns-db1-cosmosdb-account"
    error_message = "failed to execute terraform apply with basic settings"
  }
}
