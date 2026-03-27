// Create a storage account
resource "azurerm_storage_account" "this" {
  name                      = var.storage_account_name
  resource_group_name       = var.resource_group_name
  location                  = var.location
  account_tier              = var.storage_account_tier
  account_replication_type  = var.storage_account_replication_type
  account_kind              = var.storage_account_kind
  access_tier               = var.storage_account_access_tier
  enable_https_traffic_only = var.storage_account_enable_https_traffic_only
  min_tls_version           = var.storage_account_min_tls_version
  tags                      = var.tags

  infrastructure_encryption_enabled = var.infrastructure_encryption_enabled

  dynamic "static_website" {
    for_each = var.static_website_enabled == true ? [1] : []
    content {
      index_document     = var.static_website_index_document
      error_404_document = var.static_website_error_404_document
    }
  }

  dynamic "blob_properties" {
    for_each = ((var.storage_account_kind == "BlockBlobStorage" || var.storage_account_kind == "StorageV2") ? [1] : [])
    content {
      versioning_enabled = var.blob_versioning_enabled

      dynamic "delete_retention_policy" {
        for_each = (var.blob_delete_retention_days == 0 ? [] : [1])
        content {
          days = var.blob_delete_retention_days
        }
      }

      dynamic "container_delete_retention_policy" {
        for_each = (var.container_delete_retention_days == 0 ? [] : [1])
        content {
          days = var.container_delete_retention_days
        }
      }
    }
  }

  network_rules {
    default_action             = var.default_action
    bypass                     = ["AzureServices"]
    ip_rules                   = var.allowed_ip_list
    virtual_network_subnet_ids = var.allowed_subnet_ids
  }
}

#setup diagnostic settings
resource "azurerm_monitor_diagnostic_setting" "sa_diagnostic_blobs" {
  count                      = var.enable_logs_for_blob == true ? 1 : 0
  name                       = "${var.storage_account_name}-diagnostic-blobs"
  target_resource_id         = "${azurerm_storage_account.this.id}/blobServices/default/"
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
}

resource "azurerm_monitor_diagnostic_setting" "sa_diagnostic_table" {
  count                      = var.enable_logs_for_table == true ? 1 : 0
  name                       = "${var.storage_account_name}-diagnostic-table"
  target_resource_id         = "${azurerm_storage_account.this.id}/tableServices/default/"
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
}

resource "azurerm_monitor_diagnostic_setting" "sa_diagnostic_queue" {
  count                      = var.enable_logs_for_queue == true ? 1 : 0
  name                       = "${var.storage_account_name}-diagnostic-queue"
  target_resource_id         = "${azurerm_storage_account.this.id}/queueServices/default/"
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
}

resource "azurerm_monitor_diagnostic_setting" "sa_diagnostic_file" {
  count                      = var.enable_logs_for_file == true ? 1 : 0
  name                       = "${var.storage_account_name}-diagnostic-file"
  target_resource_id         = "${azurerm_storage_account.this.id}/fileServices/default/"
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "Audit"
  }
}




