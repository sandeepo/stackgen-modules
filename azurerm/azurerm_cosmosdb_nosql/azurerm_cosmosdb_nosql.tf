resource "azurerm_cosmosdb_account" "this" {
  name                              = "${var.nosql_db_name}-cosmosdb-account"
  resource_group_name               = var.resource_group_name
  location                          = var.location
  offer_type                        = "Standard"
  kind                              = "GlobalDocumentDB"
  automatic_failover_enabled        = var.enable_automatic_failover ? true : null
  public_network_access_enabled     = var.public_network_access_enabled
  ip_range_filter                   = length(var.allowed_ip_ranges) != 0 ? join(",", var.allowed_ip_ranges) : null
  is_virtual_network_filter_enabled = length(var.allowed_subnet_ids) != 0 ? true : null
  geo_location {
    location          = var.location
    failover_priority = 0
  }

  dynamic "capabilities" {
    for_each = var.capabilities
    content {
      name = capabilities.value
    }
  }

  dynamic "backup" {
    for_each = var.backup != null && length(var.backup) > 0 ? [var.backup[0]] : []
    content {
      type                = backup.value.type
      interval_in_minutes = backup.value.interval_in_minutes
      retention_in_hours  = backup.value.retention_in_hours
    }
  }

  dynamic "geo_location" {
    for_each = var.failover_region != "" && var.enable_automatic_failover ? [1] : []
    content {
      location          = var.failover_region
      failover_priority = 1
    }
  }

  consistency_policy {
    consistency_level = var.consistency_level
  }

  dynamic "virtual_network_rule" {
    for_each = var.allowed_subnet_ids
    content {
      id                                   = virtual_network_rule.value
      ignore_missing_vnet_service_endpoint = true
    }
  }

  identity {
    type         = length(var.user_managed_identities) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
    identity_ids = length(var.user_managed_identities) > 0 ? var.user_managed_identities : null
  }
}

resource "azurerm_cosmosdb_sql_database" "this" {
  name                = var.nosql_db_name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name

  autoscale_settings {
    max_throughput = var.max_throughput
  }
}

#setup diagnostic settings
resource "azurerm_monitor_diagnostic_setting" "cosmosdb_diagnostic" {
  count                      = var.log_analytics_workspace_id != "" ? 1 : 0
  name                       = "${var.nosql_db_name}-diagnostic-settings"
  target_resource_id         = azurerm_cosmosdb_account.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
  metric {
    category = "AllMetrics"
  }
}
resource "azurerm_cosmosdb_sql_container" "this" {
  name                = var.container_name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
  database_name       = azurerm_cosmosdb_sql_database.this.name
  partition_key_path  = var.partition_key_path

  autoscale_settings {
    max_throughput = var.max_throughput
  }

  unique_key {
    paths = var.unique_keys_list
  }
}










