resource "azurerm_cosmosdb_postgresql_cluster" "this" {
  name                                 = var.pgsql_cluster_name
  resource_group_name                  = var.resource_group_name
  location                             = var.location
  administrator_login_password         = var.administrator_login_password
  coordinator_storage_quota_in_mb      = var.coordinator_storage
  coordinator_vcore_count              = var.coordinator_vcore_count
  node_count                           = var.worker_count
  node_vcores                          = var.worker_vcore
  node_storage_quota_in_mb             = var.worker_storage
  coordinator_public_ip_access_enabled = var.coordinator_public_access
  ha_enabled                           = var.high_availability
}

resource "azurerm_cosmosdb_postgresql_firewall_rule" "this" {
  count            = var.enable_firewall ? 1 : 0
  name             = "firewallrule-1"
  cluster_id       = azurerm_cosmosdb_postgresql_cluster.this.id
  start_ip_address = var.start_ip
  end_ip_address   = var.end_ip
}

#setup diagnostic settings
resource "azurerm_monitor_diagnostic_setting" "cosmosdb_diagnostic" {
  count                      = var.log_analytics_workspace_id != "" ? 1 : 0
  name                       = "${var.pgsql_cluster_name}-diagnostic-settings"
  target_resource_id         = azurerm_cosmosdb_postgresql_cluster.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
  metric {
    category = "AllMetrics"
  }
}


