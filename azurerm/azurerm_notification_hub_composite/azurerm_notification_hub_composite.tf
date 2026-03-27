resource "azurerm_notification_hub_namespace" "this" {
  name                = var.namespace_name
  resource_group_name = var.resource_group_name
  location            = var.location
  namespace_type      = var.namespace_type
  sku_name            = var.sku_name
}

resource "azurerm_notification_hub" "this" {
  name                = var.name
  namespace_name      = azurerm_notification_hub_namespace.this.name
  resource_group_name = azurerm_notification_hub_namespace.this.resource_group_name
  location            = azurerm_notification_hub_namespace.this.location
}



