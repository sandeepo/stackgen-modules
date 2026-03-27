locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_kms_crypto_key" "this" {
  name            = var.name
  key_ring        = var.key_ring
  rotation_period = var.rotation_period != null ? "${var.rotation_period}s" : null

  lifecycle {
    prevent_destroy = true
  }
}

# ============== IAM BINDINGS ==================
resource "google_kms_crypto_key_iam_member" "binding" {
  for_each = local.bindings_map

  crypto_key_id = google_kms_crypto_key.this.id
  role          = each.value.role
  member        = each.value.member
}