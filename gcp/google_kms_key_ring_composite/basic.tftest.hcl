variables {
  name     = "ring"
  location = "us-west2"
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
    condition     = google_kms_key_ring.this.name == "ring"
    error_message = "google_kms_key_ring did not create correctly"
  }
}