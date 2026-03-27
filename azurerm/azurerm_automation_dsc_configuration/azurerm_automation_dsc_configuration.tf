resource "azurerm_automation_account" "this" {
  name                = var.automation_account_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = var.automation_account_sku
}

resource "azurerm_automation_dsc_configuration" "this" {
  name                    = var.name
  resource_group_name     = azurerm_automation_account.this.resource_group_name
  automation_account_name = azurerm_automation_account.this.name
  location                = azurerm_automation_account.this.location
  content_embedded        = var.content_embedded
}