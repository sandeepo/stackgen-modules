data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                       = var.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = var.key_vault_sku_name
  purge_protection_enabled   = var.purge_protection_enabled
  soft_delete_retention_days = var.purge_protection_enabled ? var.soft_delete_retention_days : null
  enable_rbac_authorization  = var.enable_rbac_authorization
  tags                       = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "${var.key_vault_name}-diagnostic-settings"
  target_resource_id         = azurerm_key_vault.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "Audit"
  }
  metric {
    category = "AllMetrics"
  }
}

