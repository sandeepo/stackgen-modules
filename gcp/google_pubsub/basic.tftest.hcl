variables {
  name                       = "pubsub-test"
  ack_deadline_seconds       = 10
  message_retention_duration = 600
  push_endpoint              = "https://example.com/push"
  iam_roles                  = []
}

run "test" {
  command = apply

  assert {
    condition     = google_pubsub_topic.topic.name == "pubsub-test"
    error_message = "google_pubsub_topic was unsucessful"
  }
}