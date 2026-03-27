#tftest.hcl
variables {
  subscription_id        = "0000000-0000-0000-0000-000000000000"
  create_resource_group  = true
  resource_group_name    = "test-mysql-flexible-group"
  location               = "eastus"
  mysql_server_name      = "test-mysql-flexible-server"
  administrator_username = "mysqladmin"
  administrator_password = "P@ssw0rd!"
  mysql_database_name    = "mydatabase"
  mysql_configuration    = {}
  allow_ips              = []
}

run "basic" {
  command = plan
  assert {
    condition     = azurerm_mysql_flexible_server.this.name == "test-mysql-flexible-server"
    error_message = "failed to execute terraform plan with RBAC enabled for mongodb"
  }
}

run "with_delegated_subnet" {
  command = plan
  variables {
    delegated_subnet_id = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/example-resource-group/providers/Microsoft.Network/virtualNetworks/virtualNetworksValue/subnets/subnetValue"
  }
  assert {
    condition     = azurerm_mysql_flexible_server.this.delegated_subnet_id == "/subscriptions/12345678-1234-9876-4563-123456789012/resourceGroups/example-resource-group/providers/Microsoft.Network/virtualNetworks/virtualNetworksValue/subnets/subnetValue"
    error_message = "failed to execute terraform plan with RBAC enabled for mongodb"
  }
}

run "with_private_dns_zone" {
  command = plan
  variables {
    delegated_subnet_id = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/example-resource-group/providers/Microsoft.Network/virtualNetworks/virtualNetworksValue/subnets/subnetValue"
    private_dns_zone_id = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/example-resource-group/providers/Microsoft.Network/privateDnsZones/privateDnsZoneValue"
  }
  assert {
    condition     = azurerm_mysql_flexible_server.this.private_dns_zone_id == "/subscriptions/12345678-1234-9876-4563-123456789012/resourceGroups/example-resource-group/providers/Microsoft.Network/privateDnsZones/privateDnsZoneValue"
    error_message = "failed to execute terraform plan with RBAC enabled for mongodb"
  }
}

run "mode_point_in_time_restore" {
  command = plan
  variables {
    create_mode                       = "PointInTimeRestore"
    source_server_id                  = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/example-resource-group/providers/Microsoft.DBforMySQL/flexibleServers/flexibleServerValue"
    point_in_time_restore_time_in_utc = "2021-08-01T00:00:00Z"
  }
  assert {
    condition     = azurerm_mysql_flexible_server.this.point_in_time_restore_time_in_utc == "2021-08-01T00:00:00Z"
    error_message = "failed to execute terraform plan with RBAC enabled for mongodb"
  }
}