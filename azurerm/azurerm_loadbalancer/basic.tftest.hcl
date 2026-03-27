variables {
  location              = "eastus"
  name                  = "test-lb"
  resource_group_name   = "eet-test-template"
  create_resource_group = false
  subscription_id       = "0000000-0000-0000-0000-000000000000"
}

run "internal" {
  assert {
    condition     = azurerm_lb.lb.sku == "Standard"
    error_message = "The SKU should be Standard"
  }

  // azurerm_public_ip.public_ip should not have been provisioned
  assert {
    condition     = length(azurerm_public_ip.public_ip) == 0
    error_message = "The public IP should not have been provisioned"
  }

  // no outbound rule 
  assert {
    condition     = length(azurerm_lb_outbound_rule.rule) == 0
    error_message = "The outbound rule should not have been provisioned"
  }
}

run "public-lb" {
  variables {
    load_balancer_type = "Public"
    public_ips = [
      {
        name              = "ip"
        domain_name_label = null
        zones             = [1, 2, 3]
      }
    ]
  }

  assert {
    condition     = azurerm_lb.lb.sku == "Standard"
    error_message = "The SKU should be Standard"
  }

  assert {
    condition     = length(azurerm_public_ip.public_ip) == 1
    error_message = "The public IP should not have been provisioned"
  }

  assert {
    condition     = azurerm_lb.lb.frontend_ip_configuration[0].public_ip_address_id == azurerm_public_ip.public_ip["enabled"].id
    error_message = "The public IP should be associated with the load balancer"
  }

  assert {
    condition     = length(azurerm_lb_outbound_rule.rule) == 0
    error_message = "no outbound rule"
  }
}

run "public-lb-with-nat-enabled" {
  variables {
    load_balancer_type = "Public"
    public_ips = [
      {
        name              = "ip"
        domain_name_label = null
        zones             = [1, 2, 3]
      }
    ]
    backend_address_pools = ["mypool"]
    outbound_rules = [
      {
        name                           = "my-outbound-rule"
        protocol                       = "All"
        allocated_outbound_ports       = 24
        idle_timeout_in_minutes        = 60
        backend_address_pool_name      = "mypool"
        frontend_ip_configuration_name = []
      }
    ]
  }

  assert {
    condition     = azurerm_lb_outbound_rule.rule["my-outbound-rule"].loadbalancer_id == azurerm_lb.lb.id
    error_message = "outbound rule should be associated with the load balancer"
  }

  assert {
    condition     = azurerm_lb.lb.sku == "Standard"
    error_message = "The SKU should be Standard"
  }

  assert {
    condition     = length(azurerm_public_ip.public_ip) == 1
    error_message = "The public IP should not have been provisioned"
  }

  assert {
    condition     = azurerm_lb.lb.frontend_ip_configuration[0].public_ip_address_id == azurerm_public_ip.public_ip["enabled"].id
    error_message = "The public IP should be associated with the load balancer"
  }
}

run "public-lb-with-nat-and-custom-settings" {
  variables {
    load_balancer_type = "Public"
    public_ips = [
      {
        name              = "ip"
        domain_name_label = null
        zones             = [1, 2, 3]
      }
    ]
    backend_address_pools = ["mypool"]
    outbound_rules = [
      {
        name                           = "my-outbound-rule"
        protocol                       = "Tcp"
        allocated_outbound_ports       = 24
        idle_timeout_in_minutes        = 60
        backend_address_pool_name      = "mypool"
        frontend_ip_configuration_name = []
      }
    ]
    probes = [
      {
        name                = "myprobe"
        protocol            = "Https"
        request_path        = "path"
        port                = 80
        interval_in_seconds = 60
        number_of_probes    = 2
      }
    ]
    rules = [
      {
        name                           = "myrule"
        protocol                       = "Tcp"
        frontend_port                  = 80
        backend_port                   = 90
        frontend_ip_configuration_name = "PublicLoadBalancer"
        probe_name                     = "myprobe"
        backend_address_pool_name      = "mypool"
      }
    ]
  }

  assert {
    condition     = azurerm_lb_outbound_rule.rule["my-outbound-rule"].loadbalancer_id == azurerm_lb.lb.id
    error_message = "outbound rule should be associated with the load balancer"
  }

  assert {
    condition     = azurerm_lb_outbound_rule.rule["my-outbound-rule"].allocated_outbound_ports == 24
    error_message = "outbound rule should have allocated ports set to 24"
  }

  assert {
    condition     = azurerm_lb_outbound_rule.rule["my-outbound-rule"].protocol == "Tcp"
    error_message = "outbound rule should have protocol set to Tcp"
  }

  assert {
    condition     = azurerm_lb_probe.probe["myprobe"].protocol == "Https"
    error_message = "Probe not created correctly"
  }

  assert {
    condition     = azurerm_lb_rule.rule["myrule"].protocol == "Tcp"
    error_message = "Rule not created correctly"
  }
}
