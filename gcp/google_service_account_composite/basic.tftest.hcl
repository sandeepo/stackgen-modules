variables {
  account_id   = "account"
  display_name = "name"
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
    condition     = google_service_account.this.account_id == "account"
    error_message = "google_service_account did not create correctly"
  }
}