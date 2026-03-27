locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_bigquery_dataset" "this" {
  dataset_id                  = var.dataset_id
  friendly_name               = var.friendly_name
  description                 = var.description
  default_table_expiration_ms = var.default_table_expiration_ms

  dynamic "access" {
    for_each = var.access
    content {
      role          = access.value.role
      user_by_email = access.value.user_by_email
    }
  }

}

resource "google_bigquery_table" "this" {
  dataset_id          = google_bigquery_dataset.this.dataset_id
  table_id            = var.table_id
  schema              = var.schema
  deletion_protection = var.deletion_protection
  labels              = var.labels


  dynamic "external_data_configuration" {
    for_each = var.external_data_configuration
    content {
      autodetect    = external_data_configuration.value.autodetect
      source_format = external_data_configuration.value.source_format
      source_uris   = external_data_configuration.value.source_uris
      compression   = external_data_configuration.value.compression
    }

  }
}

resource "google_bigquery_table_iam_member" "binding" {
  for_each   = local.bindings_map
  dataset_id = google_bigquery_dataset.this.dataset_id
  table_id   = google_bigquery_table.this.table_id
  role       = each.value.role
  member     = each.value.member
}

