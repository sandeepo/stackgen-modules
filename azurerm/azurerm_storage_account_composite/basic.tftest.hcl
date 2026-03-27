variables {
  //provider level variables
  subscription_id       = "0000000-0000-0000-0000-000000000000"
  location              = "West US 2"
  create_resource_group = false
  resource_group_name   = "errr-test-2"

  // Storage Account Variables
  storage_account_name                      = "test-storage-account-123456"
  storage_account_tier                      = "Standard"
  storage_account_replication_type          = "LRS"
  storage_account_kind                      = "StorageV2"
  blob_versioning_enabled                   = true
  blob_delete_retention_days                = 1
  container_delete_retention_days           = 1
  infrastructure_encryption_enabled         = true
  storage_account_min_tls_version           = "TLS1_2"
  storage_account_enable_https_traffic_only = true
  storage_account_access_tier               = "Hot"
  tags = {
    "Owner" = "err"
  }
}

run "validate" {
  command = apply
  assert {
    condition     = output.storage_account_id != ""
    error_message = "Error: creating Azure Storage Account"
  }
}
