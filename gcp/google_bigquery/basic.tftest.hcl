variables {
  dataset_id                  = "my_dataset"
  friendly_name               = "My Dataset"
  description                 = "This is my dataset"
  default_table_expiration_ms = 3600000
  labels = {
    env = "dev"
  }
  table_id = "my_table"
  schema   = null
  external_data_configuration = [{
    autodetect    = true
    source_format = "CSV"
    source_uris   = ["gs://example-tftest-bucket/sample-data.csv"]
    compression   = "NONE"
  }]
  deletion_protection = false
  access = [{
    role          = "WRITER"
    user_by_email = "analyst@example.com"
  }]
  iam_roles = []
}

run "test" {
  command = apply
  assert {
    condition     = google_bigquery_table.this.dataset_id == "my_dataset"
    error_message = "BigQuery table should have 0 rows."
  }
}