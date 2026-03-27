locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}
resource "google_service_account" "this" {
  account_id   = var.account_id
  display_name = var.display_name
}

# ============== IAM BINDINGS ==================
resource "google_service_account_iam_member" "binding" {
  for_each = local.bindings_map

  service_account_id = google_service_account.this.id
  role               = each.value.role
  member             = each.value.member
}
