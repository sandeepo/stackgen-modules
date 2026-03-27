variables {
  subscription_id                   = "0000000-0000-0000-0000-000000000000"
  location                          = "East US"
  resource_group_name               = "eet-test-template"
  create_resource_group             = false
  cluster_name                      = "aks-tftest-demo"
  dns_prefix                        = "testprofile2"
  node_pool_name                    = "testakspool2"
  node_count                        = 1
  vm_size                           = "Standard_DS2_v2"
  private_cluster_enabled           = true
  enable_auto_scaling               = false
  min_count                         = null
  max_count                         = null
  enable_disk_encryption            = true
  network_plugin                    = "azure"
  network_mode                      = null
  network_policy                    = "azure"
  http_application_routing_enabled  = false
  ad_role_based_access_managed      = true
  azure_rbac_enabled                = false
  azure_policy_enabled              = true
  create_log_analytics_workspace_id = true
  kubernetes_version                = 1.28
  node_labels = {
    "Name"        = "dogeapi"
    "Region"      = "us-east"
    "Environment" = "dev"
  }
  admin_group_object_ids       = null
  aks_subnet_id                = "/subscriptions/0000000-0000-0000-0000-000000000000/resourceGroups/eet-test-template/providers/Microsoft.Network/virtualNetworks/vnet-3/subnets/default"
  managed_outbound_ip_count    = null
  outbound_ip_address_ids      = null
  enable_load_balancer         = true
  load_balancer_sku            = "standard"
  outbound_ports_allocated     = null
  proximity_placement_group_id = null
  outbound_ip_prefix_ids       = null
}


run "validate" {
  command = apply
  assert {
    condition     = azurerm_kubernetes_cluster.this.name == "aks-tftest-demo"
    error_message = "Azure AKS name is not correct"
  }
}
