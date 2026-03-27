// Workarounds added due to provider issue: https://github.com/hashicorp/terraform-provider-azurerm/issues/6659
// TODO: Come up with a better solution for adding the IP address to the firewall rules
data "http" "icanhazip" {
  url = "http://icanhazip.com"
}

locals {
  key_vault_name_without_hypen = replace(var.synapse_workspace_name, "_", "-")
  key_vault_name               = replace(local.key_vault_name_without_hypen, "-", "")
}

data "azurerm_client_config" "current" {}

// The account running the Terraform script must have the Storage Blob Data Contributor role on the storage account
// It will not inherit the role from the resource group / subscription
resource "azurerm_role_assignment" "this" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "time_sleep" "role_assignment_sleep" {
  create_duration = "30s"

  triggers = {
    role_assignment = azurerm_role_assignment.this.id
  }
}

resource "azurerm_storage_account" "this" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication_type
  account_kind             = var.storage_account_kind
  network_rules {
    default_action = "Deny"
    ip_rules       = [chomp(data.http.icanhazip.response_body)]
    bypass         = ["AzureServices"]
  }
}

resource "azurerm_synapse_workspace" "this" {
  name                = var.synapse_workspace_name
  resource_group_name = var.resource_group_name
  location            = var.location

  sql_administrator_login          = var.synapse_workspace_sql_admin_user
  sql_administrator_login_password = var.synapse_workspace_sql_admin_password

  storage_data_lake_gen2_filesystem_id = azurerm_storage_data_lake_gen2_filesystem.this.id

  identity {
    type = var.synapse_workspace_identity_type
  }

  dynamic "customer_managed_key" {
    for_each = var.create_customer_managed_key ? [1] : []
    content {
      key_name           = "${var.synapse_workspace_name}-key"
      key_versionless_id = azurerm_key_vault_key.this[0].versionless_id
    }
  }
  data_exfiltration_protection_enabled = var.data_exfiltration_protection_enabled
  managed_virtual_network_enabled      = var.managed_virtual_network_enabled
}

resource "azurerm_storage_data_lake_gen2_filesystem" "this" {
  name               = var.data_lake_filesystem_name
  storage_account_id = azurerm_storage_account.this.id
  depends_on         = [time_sleep.role_assignment_sleep]
}

resource "azurerm_synapse_firewall_rule" "example" {
  name                 = var.synapse_firewall_rule_name
  synapse_workspace_id = azurerm_synapse_workspace.this.id
  start_ip_address     = var.firewall_rule_start_ip_address
  end_ip_address       = var.synapse_firewall_rule_end_ip_address
}

resource "azurerm_key_vault" "this" {
  count                      = var.create_customer_managed_key ? 1 : 0
  name                       = "${local.key_vault_name}-keyvault"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7
}

resource "azurerm_key_vault_access_policy" "deployer" {
  count        = var.create_customer_managed_key ? 1 : 0
  key_vault_id = azurerm_key_vault.this[0].id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
    "GetRotationPolicy",
    "SetRotationPolicy",
    "WrapKey",
    "UnwrapKey"
  ]
  secret_permissions      = ["Get", "List", "Set", "Delete", "Backup", "Restore", "Recover", "Purge"]
  certificate_permissions = ["Get", "List", "Delete", "Backup", "Restore", "Recover", "Purge"]
}

resource "azurerm_key_vault_access_policy" "workspace_policy" {
  count        = var.create_customer_managed_key ? 1 : 0
  key_vault_id = azurerm_key_vault.this[0].id
  tenant_id    = azurerm_synapse_workspace.this.identity[0].tenant_id
  object_id    = azurerm_synapse_workspace.this.identity[0].principal_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
    "GetRotationPolicy",
    "SetRotationPolicy",
    "WrapKey",
    "UnwrapKey"
  ]
  secret_permissions      = ["Get", "List", "Set", "Delete", "Backup", "Restore", "Recover", "Purge"]
  certificate_permissions = ["Get", "List", "Delete", "Backup", "Restore", "Recover", "Purge"]
}

resource "azurerm_key_vault_key" "this" {
  count        = var.create_customer_managed_key ? 1 : 0
  name         = "${local.key_vault_name}-key"
  key_vault_id = azurerm_key_vault.this[0].id
  key_type     = "RSA"
  key_size     = 2048
  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]
  depends_on = [
    azurerm_key_vault_access_policy.deployer
  ]
  rotation_policy {
    automatic {
      time_before_expiry = "P30D"
    }

    expire_after         = "P90D"
    notify_before_expiry = "P29D"
  }
}

resource "azurerm_synapse_workspace_key" "this" {
  count                               = var.create_customer_managed_key ? 1 : 0
  customer_managed_key_versionless_id = azurerm_key_vault_key.this[0].versionless_id
  synapse_workspace_id                = azurerm_synapse_workspace.this.id
  active                              = true
  customer_managed_key_name           = "${var.synapse_workspace_name}-key"
  depends_on                          = [azurerm_key_vault_access_policy.workspace_policy]
}


resource "azurerm_synapse_workspace_aad_admin" "this" {
  synapse_workspace_id = azurerm_synapse_workspace.this.id
  login                = var.synapse_aad_admin_name
  object_id            = data.azurerm_client_config.current.object_id
  tenant_id            = data.azurerm_client_config.current.tenant_id
}

