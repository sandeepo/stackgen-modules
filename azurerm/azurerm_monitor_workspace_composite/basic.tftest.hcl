variables {
  subscription_id               = "0000000-0000-0000-0000-000000000000"
  create_resource_group         = "false"
  resource_group_name           = "errr-test-2"
  name                          = "monitorworkspace-ga"
  location                      = "eastus"
  public_network_access_enabled = false
}

run "mode_point_in_time_restore" {
  command = apply
  assert {
    condition     = azurerm_monitor_workspace.this.name == "monitorworkspace-ga"
    error_message = "Azure monitor is not correct"
  }
}
