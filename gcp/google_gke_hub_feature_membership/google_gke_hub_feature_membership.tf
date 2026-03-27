resource "google_gke_hub_feature" "feat" {
  count = var.create_new_feature ? 1 : 0

  name     = var.feature
  location = var.location
}

resource "google_gke_hub_membership" "membership" {
  count = var.create_new_membership ? 1 : 0

  membership_id = var.membership
  dynamic "endpoint" {
    for_each = var.cluster != null ? [1] : []

    content {
      gke_cluster {
        resource_link = "//container.googleapis.com/${var.cluster}"
      }
    }
  }
}

resource "google_gke_hub_feature_membership" "this" {
  feature    = var.feature
  membership = var.membership
  location   = var.location

  dynamic "mesh" {
    for_each = var.automatic_service_mesh_management != null ? [1] : []

    content {
      management = var.automatic_service_mesh_management ? "MANAGEMENT_AUTOMATIC" : "MANAGEMENT_MANUAL"
    }
  }

  dynamic "configmanagement" {
    for_each = var.use_config_sync_auto_upgrades != null || var.git_sync_repo != null ? [1] : []

    content {
      management = var.use_config_sync_auto_upgrades ? "MANAGEMENT_AUTOMATIC" : null

      config_sync {
        enabled = true

        dynamic "git" {
          for_each = var.git_sync_repo != null ? [1] : []

          content {
            sync_repo = var.git_sync_repo
          }
        }
      }
    }
  }

  dynamic "policycontroller" {
    for_each = var.policy_controller_install_spec != null ? [1] : []

    content {
      policy_controller_hub_config {
        install_spec = var.policy_controller_install_spec
      }
    }
  }
}