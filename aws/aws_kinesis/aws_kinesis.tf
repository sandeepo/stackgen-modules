resource "aws_kinesis_stream" "this" {
  name                      = var.name
  shard_count               = var.shard_count
  retention_period          = var.retention_period
  shard_level_metrics       = var.shard_level_metrics
  enforce_consumer_deletion = var.enforce_consumer_deletion
  encryption_type           = var.encryption_type
  stream_mode_details {
    stream_mode = var.stream_mode
  }
  kms_key_id = var.encryption_type == "KMS" ? aws_kms_key.custom_kinesis_key[0].key_id : null

  tags = var.tags
}

resource "aws_kinesis_stream_consumer" "this" {
  name       = var.stream_consumer_name
  stream_arn = aws_kinesis_stream.this.arn
}


data "aws_iam_policy_document" "custom_kinesis_key_policy" {
  # Allows key management using AWS IAM
  statement {
    actions = [
      "kms:*"
    ]
    effect    = "Allow"
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}


data "aws_caller_identity" "current" {}

resource "aws_kms_key" "custom_kinesis_key" {
  count               = var.encryption_type == "KMS" ? 1 : 0
  description         = "Custom KMS key for kinesis stream encryption"
  enable_key_rotation = true
}

resource "aws_kms_alias" "alias" {
  count         = var.encryption_type == "KMS" ? 1 : 0
  name          = "alias/kinesis-${aws_kinesis_stream.this.name}"
  target_key_id = aws_kms_key.custom_kinesis_key[0].key_id
}

resource "aws_kms_key_policy" "custom_kinesis_key_policy" {
  count  = var.encryption_type == "KMS" ? 1 : 0
  key_id = aws_kms_key.custom_kinesis_key[0].id
  policy = data.aws_iam_policy_document.custom_kinesis_key_policy.json
}




