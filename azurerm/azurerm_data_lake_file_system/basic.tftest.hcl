variables {
  location                 = "eastus"
  resource_group_name      = "my-test-rsc"
  storage_account_name     = "mystrggabr"
  account_tier             = "Standard"
  account_replication_type = "LRS"
  name                     = "my-data-lake"
  allowed_headers          = ["myheader"]
  allowed_methods          = ["GET"]
  allowed_origins          = ["myorigin"]
  exposed_headers          = ["myexports"]
  max_age_in_seconds       = 0
  delete                   = true
  read                     = true
  write                    = true
  logging_version          = "1.0"
}

run "test" {
  command = plan
  assert {
    condition     = azurerm_storage_data_lake_gen2_filesystem.this.name == "my-data-lake"
    error_message = "There was an error testing Azure Storage Data Lake"
  }
}