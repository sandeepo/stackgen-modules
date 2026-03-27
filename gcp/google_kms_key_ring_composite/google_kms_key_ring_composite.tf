locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}
resource "google_kms_key_ring" "this" {
  name     = var.name
  location = var.location
}

# ============== IAM BINDINGS ==================
resource "google_kms_key_ring_iam_member" "binding" {
  for_each = local.bindings_map

  key_ring_id = google_kms_key_ring.this.id
  role        = each.value.role
  member      = each.value.member
}