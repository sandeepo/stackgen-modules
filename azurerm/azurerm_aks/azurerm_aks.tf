
data "azurerm_client_config" "current" {}

resource "azurerm_user_assigned_identity" "this" {
  location            = var.location
  name                = "${var.cluster_name}-workload-identity"
  resource_group_name = var.resource_group_name
}





resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix

  kubernetes_version = var.kubernetes_version
  identity {
    type = "UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.this.id,
    ]
  }
  default_node_pool {
    name                         = var.node_pool_name
    node_count                   = var.node_count
    vm_size                      = var.vm_size
    enable_auto_scaling          = var.enable_auto_scaling
    max_count                    = var.max_count
    min_count                    = var.min_count
    node_labels                  = var.node_labels
    proximity_placement_group_id = var.proximity_placement_group_id
    vnet_subnet_id               = var.aks_subnet_id
    temporary_name_for_rotation  = "temp"
  }
  private_cluster_enabled = var.private_cluster_enabled
  disk_encryption_set_id  = var.enable_disk_encryption ? azurerm_disk_encryption_set.this[0].id : null

  network_profile {
    network_plugin    = var.network_plugin
    network_mode      = var.network_mode
    network_policy    = var.network_policy
    load_balancer_sku = var.enable_load_balancer ? var.load_balancer_sku : null

    dynamic "load_balancer_profile" {
      for_each = var.enable_load_balancer ? [1] : []
      content {
        outbound_ports_allocated  = var.outbound_ports_allocated
        managed_outbound_ip_count = var.managed_outbound_ip_count
        outbound_ip_address_ids   = var.outbound_ip_address_ids
        outbound_ip_prefix_ids    = var.outbound_ip_prefix_ids
      }
    }
  }
  http_application_routing_enabled = var.http_application_routing_enabled

  azure_active_directory_role_based_access_control {
    managed                = var.ad_role_based_access_managed
    azure_rbac_enabled     = var.azure_rbac_enabled
    admin_group_object_ids = var.admin_group_object_ids
  }
  azure_policy_enabled = var.azure_policy_enabled

  dynamic "oms_agent" {
    for_each = var.create_log_analytics_workspace_id ? [1] : []
    content {
      log_analytics_workspace_id = azurerm_log_analytics_workspace.this[0].id
    }
  }
}

resource "azurerm_key_vault" "this" {
  count                       = var.enable_disk_encryption ? 1 : 0
  name                        = "${var.cluster_name}-kv1"
  location                    = var.location
  resource_group_name         = var.resource_group_name
  sku_name                    = "standard"
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  enabled_for_disk_encryption = true
  purge_protection_enabled    = true
}

resource "azurerm_key_vault_key" "this" {
  count        = var.enable_disk_encryption ? 1 : 0
  name         = "${var.cluster_name}-key"
  key_vault_id = azurerm_key_vault.this[0].id
  key_type     = "RSA"
  key_size     = 2048

  depends_on = [
    azurerm_key_vault_access_policy.user_policy
  ]

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  rotation_policy {
    automatic {
      time_before_expiry = "P30D"
    }

    expire_after         = "P90D"
    notify_before_expiry = "P29D"
  }
}

resource "azurerm_disk_encryption_set" "this" {
  count               = var.enable_disk_encryption ? 1 : 0
  name                = "${var.cluster_name}-des"
  resource_group_name = var.resource_group_name
  location            = var.location

  key_vault_key_id = azurerm_key_vault_key.this[0].id
  identity {
    type = "SystemAssigned"
  }

  tags = {
    environment = "production"
  }
}

resource "azurerm_key_vault_access_policy" "disk_encryption_policy" {
  count        = var.enable_disk_encryption ? 1 : 0
  key_vault_id = azurerm_key_vault.this[0].id
  tenant_id    = azurerm_disk_encryption_set.this[0].identity[0].tenant_id
  object_id    = azurerm_disk_encryption_set.this[0].identity[0].principal_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
    "GetRotationPolicy",
    "SetRotationPolicy",
    "WrapKey",
    "UnwrapKey"
  ]
  secret_permissions      = ["Get", "List", "Set", "Delete", "Backup", "Restore", "Recover", "Purge"]
  certificate_permissions = ["Get", "List", "Delete", "Backup", "Restore", "Recover", "Purge"]
}

resource "azurerm_key_vault_access_policy" "user_policy" {
  count        = var.enable_disk_encryption ? 1 : 0
  key_vault_id = azurerm_key_vault.this[0].id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
    "GetRotationPolicy",
    "SetRotationPolicy",
    "WrapKey",
    "UnwrapKey"
  ]
  secret_permissions      = ["Get", "List", "Set", "Delete", "Backup", "Restore", "Recover", "Purge"]
  certificate_permissions = ["Get", "List", "Delete", "Backup", "Restore", "Recover", "Purge"]
}

resource "azurerm_log_analytics_workspace" "this" {
  count               = var.create_log_analytics_workspace_id ? 1 : 0
  name                = "${var.cluster_name}-log-workspace"
  location            = var.location
  resource_group_name = var.resource_group_name
  retention_in_days   = 30
}

resource "azurerm_role_assignment" "aks_subnet" {
  count                = var.aks_subnet_id != null && var.aks_subnet_id != "" ? 1 : 0
  scope                = var.aks_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}