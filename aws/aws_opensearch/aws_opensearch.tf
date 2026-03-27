data "aws_iam_policy_document" "access_policies" {
  count = var.enable_access_policies ? 1 : 0

  statement {
    actions   = ["es:*"]
    effect    = "Allow"
    resources = ["${aws_opensearch_domain.this.arn}/*"]

    condition {
      test     = "IpAddress"
      variable = "aws:SourceIp"
      values   = var.allowed_ip_ranges
    }

    principals {
      identifiers = ["*"]
      type        = "AWS"
    }
  }
}

resource "aws_opensearch_domain_policy" "main" {
  count           = var.enable_access_policies ? 1 : 0
  domain_name     = aws_opensearch_domain.this.domain_name
  access_policies = data.aws_iam_policy_document.access_policies[0].json
}

data "aws_iam_policy_document" "custom_os_key_policy" {
  statement {
    actions = [
      "kms:CreateAlias",
      "kms:CreateKey",
      "kms:DeleteAlias",
      "kms:Describe*",
      "kms:Enable*",
      "kms:Get*",
      "kms:List*",
      "kms:Put*",
      "kms:Revoke*",
      "kms:Update*",
      "kms:TagResource",
      "kms:UntagResource",
      "kms:ScheduleKeyDeletion",
      "kms:CancelKeyDeletion",
    ]
    effect    = "Allow"
    resources = ["*"]
    principals {
      type        = "Service"
      identifiers = ["es.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["es.${var.region}.amazonaws.com"]
    }
    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }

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


resource "aws_kms_key" "custom_os_key" {
  count               = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  description         = "Custom KMS key for OpenSearch encryption at rest"
  enable_key_rotation = true
}

resource "aws_kms_alias" "a" {
  count         = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  name          = "alias/opensearch-${aws_opensearch_domain.this.domain_name}"
  target_key_id = aws_kms_key.custom_os_key[0].key_id
}

resource "aws_kms_key_policy" "custom_os_key_policy" {
  count  = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  key_id = aws_kms_key.custom_os_key[0].id
  policy = data.aws_iam_policy_document.custom_os_key_policy.json
}



resource "aws_opensearch_domain" "this" {
  domain_name    = var.domain_name
  engine_version = var.engine_version
  tags           = var.tags

  dynamic "node_to_node_encryption" {
    for_each = var.node_to_node_encryption_enabled ? [1] : []
    content {
      enabled = true
    }
  }

  dynamic "encrypt_at_rest" {
    for_each = var.encryption_at_rest_enabled ? [1] : []
    content {
      enabled    = true
      kms_key_id = var.encryption_at_rest_use_custom_kms_key ? aws_kms_key.custom_os_key[0].key_id : null
    }
  }

  advanced_options = var.advanced_options

  domain_endpoint_options {
    enforce_https       = var.enforce_https
    tls_security_policy = var.tls_security_policy
    custom_endpoint     = var.custom_endpoint
  }

  log_publishing_options {
    cloudwatch_log_group_arn = var.publish_logs_to_cloudwatch ? aws_cloudwatch_log_group.this[0].arn : null
    enabled                  = var.publish_logs_to_cloudwatch
    log_type                 = var.log_type
  }

  dynamic "vpc_options" {
    for_each = var.vpc_options ? [1] : []
    content {
      subnet_ids         = var.vpc_subnet_ids
      security_group_ids = var.vpc_security_group_ids
    }
  }

  ebs_options {
    ebs_enabled = var.ebs_enabled
    volume_size = var.volume_size
    volume_type = var.volume_type
  }
}

resource "aws_cloudwatch_log_group" "this" {
  count             = var.publish_logs_to_cloudwatch ? 1 : 0
  name              = "/aws/opensearch/${var.domain_name}"
  retention_in_days = var.cloudwatch_retention_in_days
}

data "aws_iam_policy_document" "cloudwatch_logs_policy" {
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:PutLogEventsBatch",
    ]

    resources = ["arn:aws:logs:*"]

    principals {
      identifiers = ["es.amazonaws.com"]
      type        = "Service"
    }
  }
}


resource "aws_cloudwatch_log_resource_policy" "policy" {
  count           = var.publish_logs_to_cloudwatch ? 1 : 0
  policy_name     = "OpenSearchLogsPolicy"
  policy_document = data.aws_iam_policy_document.cloudwatch_logs_policy.json
}

data "aws_caller_identity" "current" {}

resource "aws_iam_service_linked_role" "opensearch_service_linked_role" {
  count            = var.create_service_linked_role ? 1 : 0
  aws_service_name = "es.amazonaws.com"
}


