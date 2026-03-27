locals {
  bindings_map = {
    for i, binding in var.iam_roles : i => binding
  }
}

resource "google_pubsub_topic" "topic" {
  name = var.name
}

resource "google_pubsub_subscription" "subscription" {
  name  = "${var.name}-subscription"
  topic = google_pubsub_topic.topic.name

  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = var.message_retention_duration == null ? null : "${var.message_retention_duration}s"

  dynamic "push_config" {
    for_each = var.push_endpoint != null ? [1] : []

    content {
      push_endpoint = var.push_endpoint
    }
  }
}

# ============== IAM BINDINGS ==================
resource "google_pubsub_topic_iam_member" "binding" {
  for_each = local.bindings_map

  topic  = google_pubsub_topic.topic.name
  role   = each.value.role
  member = each.value.member
}