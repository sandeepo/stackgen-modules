locals {
  total_user_managed_identities     = length(var.user_identity_for_encryption) > 0 ? concat(var.user_managed_identities, [var.user_identity_for_encryption]) : var.user_managed_identities
  primary_user_assigned_identity_id = length(local.total_user_managed_identities) > 0 ? local.total_user_managed_identities[0] : null
}

resource "azurerm_mssql_server" "this" {
  name                         = var.mssql_server_name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = var.mssql_version
  administrator_login          = var.administrator_login_username
  administrator_login_password = var.administrator_login_password
  connection_policy            = var.connection_policy

  transparent_data_encryption_key_vault_key_id = var.transparent_data_encryption_key_vault_key_id != "" ? var.transparent_data_encryption_key_vault_key_id : null
  minimum_tls_version                          = var.minimum_tls_version
  public_network_access_enabled                = var.public_network_access_enabled
  outbound_network_restriction_enabled         = var.outbound_network_restriction_enabled

  dynamic "identity" {
    for_each = length(local.total_user_managed_identities) > 0 ? [1] : []
    content {
      type         = "SystemAssigned, UserAssigned"
      identity_ids = local.total_user_managed_identities
    }
  }
  primary_user_assigned_identity_id = local.primary_user_assigned_identity_id

  tags = var.tags
}

resource "azurerm_mssql_database" "this" {
  name               = var.mssql_database_name
  server_id          = azurerm_mssql_server.this.id
  collation          = var.collation
  license_type       = var.license_type
  max_size_gb        = var.max_size_gb
  read_scale         = var.read_scale
  sku_name           = var.sku_name
  zone_redundant     = var.zone_redundant
  geo_backup_enabled = var.geo_backup_enabled

  transparent_data_encryption_enabled                        = var.transparent_data_encryption_enabled == true ? true : null
  transparent_data_encryption_key_vault_key_id               = var.transparent_data_encryption_key_vault_key_id != "" ? var.transparent_data_encryption_key_vault_key_id : null
  transparent_data_encryption_key_automatic_rotation_enabled = var.transparent_data_encryption_key_automatic_rotation_enabled ? true : null

  dynamic "identity" {
    for_each = length(local.total_user_managed_identities) > 0 ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = local.total_user_managed_identities
    }
  }
  dynamic "threat_detection_policy" {
    for_each = var.threat_detection_policy_state == "Enabled" ? [1] : []
    content {
      state                      = var.threat_detection_policy_state
      storage_account_access_key = var.threat_detection_policy_state == "Enabled" ? var.threat_detection_policy_storage_account_access_key : null
      storage_endpoint           = var.threat_detection_policy_state == "Enabled" ? var.threat_detection_policy_storage_endpoint : null

      retention_days       = var.threat_detection_policy_retention_days > 0 ? var.threat_detection_policy_retention_days : null
      email_account_admins = var.threat_detection_policy_email_account_admins
      email_addresses      = length(var.threat_detection_policy_email_addresses) != 0 ? var.threat_detection_policy_email_addresses : null
    }
  }

  dynamic "long_term_retention_policy" {
    for_each = var.retention_weekly != "" || var.retention_monthly != "" || var.retention_yearly != "" ? [1] : []
    content {
      weekly_retention          = var.retention_weekly
      monthly_retention         = var.retention_monthly
      yearly_retention          = var.retention_yearly
      week_of_year              = var.retention_week_of_year
      immutable_backups_enabled = var.immutable_backups_enabled
    }
  }

  dynamic "short_term_retention_policy" {
    for_each = var.short_term_retention_policy_retention_days > 0 ? [1] : []
    content {
      retention_days           = var.short_term_retention_policy_retention_days
      backup_interval_in_hours = var.short_term_retention_policy_backup_interval_in_hours
    }
  }

  # # prevent the possibility of accidental data loss
  lifecycle {
    prevent_destroy = true
  }

  tags = var.tags
}



#when identity is SystemAssigned then object IDs can be retrieved after server has been created


