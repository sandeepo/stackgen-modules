locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_binary_authorization_attestor" "this" {
  name = var.name
  attestation_authority_note {
    note_reference = var.note_reference

    dynamic "public_keys" {
      for_each = length(var.ascii_armored_pgp_public_key) > 0 ? [1] : []
      content {
        ascii_armored_pgp_public_key = var.ascii_armored_pgp_public_key
      }
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_binary_authorization_attestor_iam_member" "binding" {
  for_each = local.bindings_map

  project  = google_binary_authorization_attestor.this.project
  attestor = google_binary_authorization_attestor.this.name
  role     = each.value.role
  member   = each.value.member
}