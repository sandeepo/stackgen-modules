variables {
  secret_id = "secret"
  replicas = [
    {
      location     = "us-west2"
      kms_key_name = "key"
    }
  ]

  iam_roles = [
    {
      role    = "role/artifactregistry.reader"
      members = ["user:jane@example.com"]
    }
  ]
}

run "test" {
  command = plan

  assert {
    condition     = google_secret_manager_secret.this.secret_id == "secret"
    error_message = "google_secret_manager_secret did not create correctly"
  }
}