resource "azurerm_storage_account" "this" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type

  blob_properties {
    cors_rule {
      allowed_headers    = var.allowed_headers
      allowed_methods    = var.allowed_methods
      allowed_origins    = var.allowed_origins
      exposed_headers    = var.exposed_headers
      max_age_in_seconds = var.max_age_in_seconds
    }
  }

  queue_properties {
    logging {
      delete  = var.delete
      read    = var.read
      version = var.logging_version
      write   = var.write
    }
  }
}

resource "azurerm_storage_data_lake_gen2_filesystem" "this" {
  name               = var.name
  storage_account_id = azurerm_storage_account.this.id
}



