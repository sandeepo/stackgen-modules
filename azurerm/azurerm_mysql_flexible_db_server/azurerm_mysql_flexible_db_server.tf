locals {
  # Flatten the allow_ips list and create a map with unique keys
  firewall_rules = {
    for idx, ip_range in coalesce(var.allow_ips, []) :
    "rule_${idx}" => ip_range
  }
}

# Define flexible server
resource "azurerm_mysql_flexible_server" "this" {
  name                   = var.mysql_server_name
  resource_group_name    = var.resource_group_name
  location               = var.location
  zone                   = var.zone
  sku_name               = var.sku_name
  administrator_login    = var.administrator_username
  administrator_password = var.administrator_password

  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled

  create_mode = var.create_mode
  version     = var.mysql_version

  delegated_subnet_id = var.delegated_subnet_id != "" ? var.delegated_subnet_id : null
  private_dns_zone_id = var.private_dns_zone_id != "" ? var.private_dns_zone_id : null

  point_in_time_restore_time_in_utc = var.point_in_time_restore_time_in_utc != "" ? var.point_in_time_restore_time_in_utc : null
  source_server_id                  = var.source_server_id != "" ? var.source_server_id : null

  storage {
    auto_grow_enabled = var.auto_grow_enabled
    size_gb           = var.size_gb
  }

  tags = var.tags
}

resource "azurerm_mysql_flexible_database" "this" {
  name                = var.mysql_database_name
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this.name
  charset             = var.charset
  collation           = var.collation

  # prevent the possibility of accidental data loss
  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_mysql_flexible_server_configuration" "this" {
  for_each            = var.mysql_configuration != null ? var.mysql_configuration : {}
  name                = each.key
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this.name
  value               = each.value
}

resource "azurerm_mysql_flexible_server_firewall_rule" "this" {
  for_each = local.firewall_rules

  name                = each.key
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this.name
  start_ip_address    = each.value.start_ip_address
  end_ip_address      = each.value.end_ip_address
}

