resource "azurerm_service_plan" "this" {
  name                = "${var.name}-asp"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = var.sku_name
  os_type             = "Windows"
}

resource "azurerm_windows_web_app" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.this.id

  zip_deploy_file               = var.zip_deploy_file == "" ? null : var.zip_deploy_file
  virtual_network_subnet_id     = var.virtual_network_subnet_id == "" ? null : var.virtual_network_subnet_id
  public_network_access_enabled = var.public_network_access_enabled
  app_settings                  = var.app_settings
  https_only                    = var.https_only
  tags                          = var.tags
  client_affinity_enabled       = var.client_affinity_enabled
  client_certificate_enabled    = var.client_certificate_enabled
  client_certificate_mode       = var.client_certificate_mode
  site_config {
    always_on    = var.always_on
    worker_count = var.worker_count
    application_stack {
      current_stack       = var.current_stack
      dotnet_core_version = var.current_stack == "dotnetcore" ? var.current_stack_version : null
      dotnet_version      = var.current_stack == "dotnet" ? var.current_stack_version : null
      java_version        = var.current_stack == "java" ? var.current_stack_version : null
      node_version        = var.current_stack == "node" ? var.current_stack_version : null
      php_version         = var.current_stack == "php" ? var.current_stack_version : null
    }
  }

  identity {
    type         = length(var.identity_ids) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
    identity_ids = length(var.identity_ids) > 0 ? var.identity_ids : null
  }

  dynamic "connection_string" {
    for_each = var.connection_string
    content {
      name  = connection_string.value.name
      type  = connection_string.value.type
      value = connection_string.value.value
    }

  }
}
