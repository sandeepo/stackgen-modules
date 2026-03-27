variables {
  //provider level variables
  subscription_id       = "0000000-0000-0000-0000-000000000000"
  location              = "West US 2"
  create_resource_group = false
  resource_group_name   = "errr-test-2"

  // Container Variables
  container_name        = "container1"
  container_access_type = "private"
  storage_account_name  = "test-storage-account-123456"
}

run "validate" {
  command = apply

  assert {
    condition     = output.storage_container_id != ""
    error_message = "Error: creating Azure Storage Container"
  }
}
