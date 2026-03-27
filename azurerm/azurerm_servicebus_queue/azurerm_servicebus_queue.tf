locals {
  servicebus_namespace_id = var.servicebus_namespace_id != null ? var.servicebus_namespace_id : azurerm_servicebus_namespace.this[0].id
}

resource "azurerm_servicebus_namespace" "this" {
  count               = var.servicebus_namespace_id == null || var.servicebus_namespace_id == "" ? 1 : 0
  name                = "${substr(var.servicebus_queue_name, 0, 44)}${random_id.random.hex}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.servicebus_sku
}

resource "random_id" "random" {
  keepers = {
    resource_group_name = var.resource_group_name
  }
  byte_length = 6
}


resource "azurerm_servicebus_queue" "this" {
  name                = var.servicebus_queue_name
  namespace_id        = local.servicebus_namespace_id
  enable_partitioning = true
}

