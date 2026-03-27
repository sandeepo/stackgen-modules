locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}
resource "google_secret_manager_secret" "this" {
  secret_id = var.secret_id

  dynamic "replication" {
    for_each = length(var.replicas) > 0 ? [1] : []
    content {
      user_managed {
        dynamic "replicas" {
          for_each = var.replicas
          content {
            location = replicas.value.location

            dynamic "customer_managed_encryption" {
              for_each = replicas.value.kms_key_name != null ? [1] : []
              content {
                kms_key_name = replicas.value.kms_key_name
              }
            }
          }
        }
      }
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_secret_manager_secret_iam_member" "binding" {
  for_each = local.bindings_map

  project   = google_secret_manager_secret.this.project
  secret_id = google_secret_manager_secret.this.secret_id
  role      = each.value.role
  member    = each.value.member
}