locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}
resource "google_artifact_registry_repository" "this" {
  repository_id = var.repository_id
  format        = var.format
  location      = var.location
  description   = var.description
}

# ============== IAM BINDINGS ==================
resource "google_artifact_registry_repository_iam_member" "binding" {
  for_each = local.bindings_map

  repository = google_artifact_registry_repository.this.repository_id
  role       = each.value.role
  member     = each.value.member
}