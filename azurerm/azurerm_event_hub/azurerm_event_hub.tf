locals {
  ns_rules_map = {
    for rule in var.namespace_authorization_rules : rule.name => rule
  }

  eh_rules_map = {
    for rule in var.eventhub_authorization_rules : rule.name => rule
  }

  eventhub_map = {
    for eh in var.eventhubs : eh.name => eh
  }

  consumer_map = {
    for cg in var.consumer_groups : cg.name => cg
  }
}

resource "azurerm_eventhub_namespace" "this" {
  name                     = var.namespace_name
  location                 = var.location
  resource_group_name      = var.resource_group_name
  sku                      = var.sku
  auto_inflate_enabled     = var.auto_inflate_enabled
  maximum_throughput_units = var.auto_inflate_enabled ? var.maximum_throughput_units : null
  capacity                 = var.capacity
  tags                     = var.tags

  dynamic "network_rulesets" {
    for_each = var.network_rulesets

    content {
      default_action = network_rulesets.value.default_action

      dynamic "ip_rule" {
        for_each = network_rulesets.value.ip_rules

        content {
          ip_mask = ip_rule.value.ip_mask
          action  = "Allow"
        }
      }

      dynamic "virtual_network_rule" {
        for_each = network_rulesets.value.virtual_network_rules

        content {
          subnet_id                                       = virtual_network_rule.value.subnet_id
          ignore_missing_virtual_network_service_endpoint = true
        }
      }
    }
  }
}

resource "azurerm_eventhub" "this" {
  for_each = local.eventhub_map


  name                = each.value.name
  namespace_name      = azurerm_eventhub_namespace.this.name
  resource_group_name = var.resource_group_name
  partition_count     = each.value.partition_count
  message_retention   = each.value.message_retention

  dynamic "capture_description" {
    for_each = each.value.capture_descriptions != null ? each.value.capture_descriptions : []

    content {
      enabled             = true
      encoding            = capture_description.value.encoding
      interval_in_seconds = capture_description.value.interval_in_seconds
      size_limit_in_bytes = capture_description.value.size_limit_in_bytes
      skip_empty_archives = capture_description.value.skip_empty_archives

      dynamic "destination" {
        for_each = capture_description.value.destinations

        content {
          name                = destination.value.name
          archive_name_format = destination.value.archive_name_format
          blob_container_name = destination.value.blob_container_name
          storage_account_id  = destination.value.storage_account_id
        }
      }
    }
  }
}

resource "azurerm_eventhub_namespace_authorization_rule" "ns_auth_rule" {
  for_each = local.ns_rules_map

  name                = each.value.name
  namespace_name      = azurerm_eventhub_namespace.this.name
  resource_group_name = var.resource_group_name

  listen = each.value.listen
  send   = each.value.send
  manage = each.value.listen && each.value.send ? each.value.manage : false

  depends_on = [azurerm_eventhub_namespace.this]
}

resource "azurerm_eventhub_authorization_rule" "eventhub_auth_rule" {
  for_each = local.eh_rules_map

  name                = each.value.name
  namespace_name      = azurerm_eventhub_namespace.this.name
  eventhub_name       = each.value.eventhub_name
  resource_group_name = var.resource_group_name

  listen = each.value.listen
  send   = each.value.send
  manage = each.value.listen && each.value.send ? each.value.manage : false

  depends_on = [azurerm_eventhub_namespace.this, azurerm_eventhub.this]
}

resource "azurerm_eventhub_consumer_group" "consumer_group" {
  for_each = local.consumer_map

  name                = each.value.name
  namespace_name      = azurerm_eventhub_namespace.this.name
  eventhub_name       = each.value.eventhub_name
  resource_group_name = var.resource_group_name
  user_metadata       = each.value.user_metadata

  depends_on = [azurerm_eventhub.this, azurerm_eventhub_namespace.this]
}
