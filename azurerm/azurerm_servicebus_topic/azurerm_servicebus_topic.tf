resource "random_id" "random" {
  keepers = {
    resource_group_name = var.resource_group_name
  }
  byte_length = 6
}

locals {
  servicebus_namespace_id = var.servicebus_namespace_id != null ? var.servicebus_namespace_id : azurerm_servicebus_namespace.this[0].id
}

resource "azurerm_servicebus_namespace" "this" {
  count                        = var.servicebus_namespace_id == null ? 1 : 0
  name                         = "${substr(var.name, 0, 44)}${random_id.random.hex}"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  sku                          = var.servicebus_namespace_sku
  capacity                     = var.capacity
  premium_messaging_partitions = var.servicebus_namespace_premium_messaging_partitions
  tags                         = var.tags
}

resource "azurerm_servicebus_topic" "this" {
  name                          = var.name
  namespace_id                  = local.servicebus_namespace_id
  status                        = "Active"
  enable_batched_operations     = var.enable_batched_operations
  enable_express                = var.enable_express
  enable_partitioning           = var.enable_partitioning
  max_message_size_in_kilobytes = var.max_message_size_in_kilobytes
  max_size_in_megabytes         = var.max_size_in_megabytes
  requires_duplicate_detection  = var.requires_duplicate_detection
  support_ordering              = var.support_ordering
}

