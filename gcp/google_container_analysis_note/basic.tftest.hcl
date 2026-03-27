variables {
  name                = "note"
  human_readable_name = "note"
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
    condition     = google_container_analysis_note.this.name == "note"
    error_message = "google_container_analysis_note did not create correctly"
  }
}