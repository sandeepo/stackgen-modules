locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_container_analysis_note" "this" {
  name = var.name
  attestation_authority {
    hint {
      human_readable_name = var.human_readable_name
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_container_analysis_note_iam_member" "binding" {
  for_each = local.bindings_map

  project = google_container_analysis_note.this.project
  note    = google_container_analysis_note.this.name
  role    = each.value.role
  member  = each.value.member
}