variables {
  name            = "key"
  key_ring        = "ring"
  rotation_period = 864001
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
    condition     = google_kms_crypto_key.this.name == "key"
    error_message = "google_kms_crypto_key did not create correctly"
  }
}