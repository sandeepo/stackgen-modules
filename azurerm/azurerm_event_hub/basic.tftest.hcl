variables {
  location                 = "eastus"
  namespace_name           = "namespace-test-45"
  resource_group_name      = "errr-test-template"
  subscription_id          = "0000000-0000-0000-0000-000000000000"
  create_resource_group    = "false"
  sku                      = "Standard"
  auto_inflate_enabled     = false
  maximum_throughput_units = null
  capacity                 = 1
  tags                     = null

  network_rules = [{
    default_action = "Allow"
    ip_rules = [{
      ip_mask = "16"
    }]

    virtual_network_rules = [{
      subnet_id = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/eet-test-template/providers/Microsoft.Network/virtualNetworks/example-vnet/subnets/default"
    }]
  }]

  network_authorization_rules = [{
    name   = "my-ns-rule"
    listen = true
    send   = false
    manage = false
  }]

  eventhub_authorization_rules = [{
    name          = "my-rule"
    eventhub_name = "eventhub"
    listen        = true
    send          = true
    manage        = true
  }]

  eventhubs = [{
    name              = "eventhub"
    namespace_name    = "namespace-test-45"
    partition_count   = 7
    message_retention = 7

    capture_descriptions = null
  }]

  consumer_groups = [{
    name          = "consumer_group"
    user_metadata = "metadata"
    eventhub_name = "eventhub"
  }]
}


run "validate" {
  command = apply
  assert {
    condition     = azurerm_eventhub_namespace.this.name == "namespace-test-45"
    error_message = "Azure EventHub is not correct"
  }
}