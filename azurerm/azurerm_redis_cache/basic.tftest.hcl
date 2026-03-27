variables {
  location                      = "eastus2"
  resource_group_name           = "test-group-sddf"
  create_resource_group         = true
  cache_name                    = "sdfe-redis-cache"
  capacity                      = 2
  family                        = "C"
  sku_name                      = "Standard"
  non_ssl_port_enabled          = false
  minimum_tls_version           = 1.2
  public_network_access_enabled = false
  patch_schedule = [{
    day_of_week        = "Tuesday"
    start_hour_utc     = 21
    maintenance_window = "PT5H"

  }]
  firewall_rule_name = "appcd_cache_rule"
  start_ip           = "10.2.3.5"
  end_ip             = "10.2.3.8"
  server_role        = "Primary"
}


run "validate" {
  command = apply
  assert {
    condition     = azurerm_redis_cache.this.name == "appcd-redis-cache"
    error_message = "Azure redis cache name is not correct"
  }
}
