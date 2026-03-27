
resource "azurerm_cosmosdb_account" "this" {
  location            = var.location
  name                = var.cosmos_db_account_name
  offer_type          = var.offer_type
  resource_group_name = var.resource_group_name
  kind                = "MongoDB"

  key_vault_key_id              = var.key_vault_key_id != "" ? var.key_vault_key_id : null
  public_network_access_enabled = var.public_network_access_enabled
  enable_automatic_failover     = var.enable_automatic_failover
  ip_range_filter               = var.ip_range_filter

  consistency_policy {
    consistency_level       = var.consistency_level
    max_interval_in_seconds = var.max_interval_in_seconds
    max_staleness_prefix    = var.max_staleness_prefix
  }

  dynamic "backup" {
    for_each = var.backup != null && length(var.backup) > 0 ? [var.backup[0]] : []
    content {
      type                = backup.value.type
      interval_in_minutes = backup.value.interval_in_minutes
      retention_in_hours  = backup.value.retention_in_hours
    }
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  dynamic "geo_location" {
    for_each = var.geo_locations
    content {
      location          = geo_location.value.location
      failover_priority = geo_location.value.failover_priority
    }
  }

  capabilities {
    name = "EnableMongo"
  }

  dynamic "capabilities" {
    for_each = var.enable_mongo_role_based_access_control ? [1] : []
    content {
      name = "EnableMongoRoleBasedAccessControl"
    }
  }

  dynamic "capabilities" {
    for_each = var.capabilities
    content {
      name = capabilities.value
    }
  }
}

resource "azurerm_cosmosdb_mongo_database" "this" {
  name                = var.database_name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
}

resource "azurerm_cosmosdb_mongo_user_definition" "this" {
  count                    = var.enable_mongo_role_based_access_control ? 1 : 0
  cosmos_mongo_database_id = azurerm_cosmosdb_mongo_database.this.id
  username                 = var.username
  password                 = var.password
}

resource "azurerm_cosmosdb_mongo_role_definition" "this" {
  count                    = var.enable_mongo_role_based_access_control && var.role_name != "" ? 1 : 0
  cosmos_mongo_database_id = azurerm_cosmosdb_mongo_database.this.id
  role_name                = var.role_name
}

#setup diagnostic settings
resource "azurerm_monitor_diagnostic_setting" "cosmosdb_diagnostic" {
  count                      = var.log_analytics_workspace_id != "" ? 1 : 0
  name                       = "${var.cosmos_db_account_name}-diagnostic-settings"
  target_resource_id         = azurerm_cosmosdb_account.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
  metric {
    category = "AllMetrics"
  }
}














