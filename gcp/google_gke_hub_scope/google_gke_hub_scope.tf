locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_gke_hub_scope" "this" {
  scope_id         = var.scope_id
  namespace_labels = var.namespace_labels
  labels           = var.labels
}

# ============== IAM BINDINGS ==================
resource "google_gke_hub_scope_iam_member" "binding" {
  for_each = local.bindings_map

  project  = google_gke_hub_scope.this.project
  scope_id = google_gke_hub_scope.this.scope_id
  role     = each.value.role
  member   = each.value.member
}