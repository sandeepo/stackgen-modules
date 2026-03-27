variables {
  scope_id = "scope"
  namespace_labels = {
    namespace1 : "namespace"
  }
  labels = {
    label1 : "label"
  }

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
    condition     = google_gke_hub_scope.this.scope_id == "scope"
    error_message = "google_gke_hub_scope did not create correctly"
  }
}