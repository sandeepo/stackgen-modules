locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_sourcerepo_repository" "repo" {
  count = var.repo_name != "" ? 1 : 0

  name = var.repo_name
}

resource "google_cloudfunctions2_function" "this" {
  name        = var.name
  location    = var.location
  description = var.description

  build_config {
    runtime               = var.runtime
    entry_point           = var.entry_point
    environment_variables = var.environment_variables
    dynamic "source" {
      for_each = var.source_type == "Storage Bucket" ? [1] : []
      content {
        storage_source {
          bucket = var.bucket
          object = var.object
        }
      }
    }
    dynamic "source" {
      for_each = var.source_type == "Google Source Repository" ? [1] : []
      content {
        repo_source {
          project_id  = var.project_id
          repo_name   = google_sourcerepo_repository.repo.name
          branch_name = var.branch_name
          dir         = var.dir
        }
      }
    }
  }

  service_config {
    max_instance_count               = var.max_instance_count
    min_instance_count               = var.min_instance_count
    available_memory                 = var.available_memory
    timeout_seconds                  = var.timeout_seconds
    max_instance_request_concurrency = var.max_instance_request_concurrency
    available_cpu                    = var.available_cpu
    environment_variables            = var.cloudfunction_env_vars
    ingress_settings                 = var.ingress_settings
    all_traffic_on_latest_revision   = true
    service_account_email            = var.service_account_email
  }


  dynamic "event_trigger" {
    for_each = var.event_type != null ? [1] : []

    content {
      event_type            = var.event_type
      trigger_region        = var.trigger_region
      pubsub_topic          = var.pubsub_topic
      service_account_email = var.service_account_email
      retry_policy          = var.retry_policy

      dynamic "event_filters" {
        for_each = var.event_filters

        content {
          attribute = event_filters.value.attribute
          value     = event_filters.value.value
          operator  = "match-path-pattern"
        }
      }
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_cloudfunctions2_function_iam_member" "binding" {
  for_each = local.bindings_map

  cloud_function = google_cloudfunctions2_function.this.name
  role           = each.value.role
  member         = each.value.member
}