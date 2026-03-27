variables {
  location                             = "eastus2"
  resource_group_name                  = "test-group-sdsf"
  synapse_workspace_name               = "syns-sdsf-workspace"
  storage_account_name                 = "srsynapsestrgaccount"
  storage_account_tier                 = "Standard"
  storage_account_replication_type     = "LRS"
  storage_account_kind                 = "StorageV2"
  synapse_workspace_sql_admin_user     = "sdd"
  synapse_workspace_sql_admin_password = "P@ssw0rd!"
  data_lake_filesystem_name            = "test-synapse-lake"
  synapse_workspace_identity_type      = "SystemAssigned"
  synapse_firewall_rule_name           = "test-firewall-sdsf"
  firewall_rule_start_ip_address       = "0.0.0.0"
  synapse_firewall_rule_end_ip_address = "255.255.255.255"
  synapse_aad_admin_name               = "ddf"
  create_customer_managed_key          = true
  managed_virtual_network_enabled      = true
  data_exfiltration_protection_enabled = true

}


run "validate" {
  command = apply
  assert {
    condition     = azurerm_synapse_workspace.this.name == "syns-sr-workspace"
    error_message = "Azure Synapse workspace name is not correct"
  }
}
