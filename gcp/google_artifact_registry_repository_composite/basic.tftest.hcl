variables {
  repository_id = "repo1"
  format        = "DOCKER"
  location      = "us-central1"
  description   = "test"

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
    condition     = google_artifact_registry_repository.this.repository_id == "repo1"
    error_message = "google_artifact_registry_repository did not generate correctly"
  }
}