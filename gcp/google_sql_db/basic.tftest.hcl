variables {
  name                   = "sample"
  database_instance_name = "sample-db-tier"
  tier                   = "db-f1-micro"
  database_version       = "MYSQL_5_7"
  ipv4_enabled           = true
  private_network        = "projects/example-tftest-project/global/networks/default"
  database_flags = [{
    name  = "log_output"
    value = "FILE"
    }, {
    name  = "log_error_verbosity"
    value = "3"
  }]
  user_name     = "testuser"
  user_type     = "CLOUD_IAM_USER"
  user_password = "testpassword"
}

run "test" {
  command = apply

  assert {
    condition     = google_sql_database.this.name == "sample"
    error_message = "google_sql_database did not create correctly"
  }
}