variables {
  name                        = "bucket"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  index_page                  = "index.html"
  error_page                  = "error.html"
  cors_origin                 = ["http://image-store.com"]
  cors_method                 = ["GET", "HEAD", "PUT", "POST", "DELETE"]
  cors_response_header        = ["*"]
  cors_max_age_seconds        = 3600
  iam_roles = [
    {
      role   = "role/artifactregistry.reader"
      member = "user:jane@example.com"
    }
  ]
  enable_versioning    = true
  default_kms_key_name = null
}

run "test" {
  command = plan

  assert {
    condition     = google_storage_bucket.this.name == "bucket"
    error_message = "google_storage_bucket did not create correctly"
  }
}