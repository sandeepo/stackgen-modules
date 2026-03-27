// standard load balancer
locals {
  lb_sku = "Standard"
  probes_map = {
    for probe in var.probes : probe.name => probe
  }
  rules_map = {
    for rule in var.rules : rule.name => rule
  }
  public_ips_map = {
    for ip in var.public_ips : ip.name => ip
  }
}

resource "azurerm_public_ip" "public_ip" {
  for_each = var.load_balancer_type == "Public" ? local.public_ips_map : {}

  location            = var.location
  name                = each.value.name
  resource_group_name = var.resource_group_name

  # A Public IP's SKU must match the SKU of the Load Balancer with which it is used.
  sku               = local.lb_sku
  allocation_method = "Static"
  domain_name_label = each.value.domain_name_label
  zones             = each.value.zones
}

resource "azurerm_lb" "lb" {
  location            = var.location
  name                = var.name
  resource_group_name = var.resource_group_name
  sku                 = local.lb_sku

  dynamic "frontend_ip_configuration" {
    for_each = azurerm_public_ip.public_ip
    content {
      name                 = frontend_ip_configuration.value.name
      public_ip_address_id = frontend_ip_configuration.value.id
    }
  }
}

resource "azurerm_lb_backend_address_pool" "pool" {
  for_each = {
    for value in var.backend_address_pools : value => value
  }

  name            = each.value
  loadbalancer_id = azurerm_lb.lb.id
}

resource "azurerm_lb_probe" "probe" {
  for_each = local.probes_map

  loadbalancer_id     = azurerm_lb.lb.id
  name                = each.value.name
  protocol            = each.value.protocol
  request_path        = each.value.request_path
  port                = each.value.port
  interval_in_seconds = each.value.interval_in_seconds
  number_of_probes    = each.value.number_of_probes
}

resource "azurerm_lb_rule" "rule" {
  for_each = local.rules_map

  loadbalancer_id                = azurerm_lb.lb.id
  name                           = each.value.name
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  probe_id                       = azurerm_lb_probe.probe[each.value.probe_name].id
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.pool[each.value.backend_address_pool_name].id]
}

resource "azurerm_lb_outbound_rule" "rule" {
  for_each = {
    for value in var.outbound_rules : value.name => value
  }

  loadbalancer_id          = azurerm_lb.lb.id
  name                     = each.value.name
  protocol                 = each.value.protocol
  allocated_outbound_ports = each.value.allocated_outbound_ports
  idle_timeout_in_minutes  = each.value.idle_timeout_in_minutes
  backend_address_pool_id  = azurerm_lb_backend_address_pool.pool[each.value.backend_address_pool_name].id

  dynamic "frontend_ip_configuration" {
    for_each = each.value.frontend_ip_configuration_name

    content {
      name = frontend_ip_configuration.value
    }
  }
}
