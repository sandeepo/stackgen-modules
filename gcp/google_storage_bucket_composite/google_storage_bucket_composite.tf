locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_storage_bucket" "this" {
  name          = var.name
  location      = var.location
  force_destroy = var.force_destroy

  uniform_bucket_level_access = var.uniform_bucket_level_access

  website {
    main_page_suffix = var.index_page
    not_found_page   = var.error_page
  }
  cors {
    origin          = var.cors_origin
    method          = var.cors_method
    response_header = var.cors_response_header
    max_age_seconds = var.cors_max_age_seconds
  }

  versioning {
    enabled = var.enable_versioning
  }

  dynamic "encryption" {
    for_each = var.default_kms_key_name != null ? [1] : []

    content {
      default_kms_key_name = var.default_kms_key_name
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_storage_bucket_iam_member" "binding" {
  for_each = local.bindings_map

  bucket = google_storage_bucket.this.name
  role   = each.value.role
  member = each.value.member
}