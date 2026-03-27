variables {
  name        = "Test-cloudfunctions"
  location    = "us-west2"
  description = "sample demo function"
  runtime     = "python312"
  entry_point = "helloworld.test"
  environment_variables = {
    env     = "prod"
    API_KEY = "test-api-key"
  }
  source_type        = "Storage Bucket"
  bucket             = "example-tftest-functions-source"
  object             = "function-source.zip"
  max_instance_count = 2
  min_instance_count = 1
  available_memory   = "256M"
  available_cpu      = 4
  dir                = null
  cloudfunction_env_vars = {
    "db" = "helloworld"
  }
  service_account_email = "tftest-runner@example-tftest-project.iam.gserviceaccount.com"

  event_type     = "my-event"
  trigger_region = null
  pubsub_topic   = null
  retry_policy   = "RETRY_POLICY_RETRY"
  event_filters = [
    {
      attribute = "att"
      value     = "value"
    }
  ]
}

provider "google" {
  project = "example-tftest-project"
}

run "test" {
  command = plan

  assert {
    condition     = google_cloudfunctions2_function.this.name == "Test-cloudfunctions"
    error_message = "Google Cloud Function did not generate correctly"
  }
}