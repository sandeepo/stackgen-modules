resource "aws_msk_cluster" "this" {
  cluster_name           = var.msk_cluster_name
  kafka_version          = var.msk_kafka_version
  number_of_broker_nodes = var.msk_number_of_broker_nodes

  broker_node_group_info {
    instance_type   = var.msk_broker_node_instance_type
    client_subnets  = var.msk_broker_node_client_subnets
    security_groups = var.msk_broker_node_security_group
    storage_info {
      ebs_storage_info {
        volume_size = var.msk_broker_node_volume_size
        dynamic "provisioned_throughput" {
          for_each = var.msk_enable_provisioned_throughput ? [1] : []
          content {
            enabled           = true
            volume_throughput = var.msk_volume_throughput
          }
        }
      }
    }
    connectivity_info {
      vpc_connectivity {
        client_authentication {
          sasl {
            iam = true
          }
        }
      }
    }

  }

  encryption_info {
    dynamic "encryption_in_transit" {
      for_each = var.enable_encryption_in_transit ? [1] : []
      content {
        client_broker = var.encryption_client_broker
        in_cluster    = var.encryption_in_cluster
      }
    }
    encryption_at_rest_kms_key_arn = var.encryption_at_rest_use_custom_kms_key ? aws_kms_key.custom_msk_key[0].arn : null

  }

  dynamic "open_monitoring" {
    for_each = var.enable_jmx_exporter_in_broker || var.enable_node_exporter_in_broker ? [1] : []
    content {
      prometheus {
        jmx_exporter {
          enabled_in_broker = var.enable_jmx_exporter_in_broker
        }
        node_exporter {
          enabled_in_broker = var.enable_node_exporter_in_broker
        }
      }
    }
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_cloudwatch_log.name
      }
    }
  }
  tags = var.tags
  client_authentication {
    sasl {
      iam = true
    }
  }
}

# cloudwatch resource for log redirection
resource "aws_cloudwatch_log_group" "msk_cloudwatch_log" {
  name              = "/aws/msk/${var.msk_cluster_name}"
  retention_in_days = var.cloudwatch_retention_in_days
}

# policy for cloud watch managment
data "aws_iam_policy_document" "cloudwatch_logs_policy" {
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:PutLogEventsBatch",
    ]

    resources = ["arn:aws:logs:*"]

    principals {
      identifiers = ["kafka.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "policy" {
  policy_name     = "MSKLogsPolicy"
  policy_document = data.aws_iam_policy_document.cloudwatch_logs_policy.json
}

# kms key for data encryption
resource "aws_kms_key" "custom_msk_key" {
  count               = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  description         = "Custom KMS key for msk encryption at rest"
  enable_key_rotation = true
}

resource "aws_kms_alias" "alias" {
  count         = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  name          = "alias/msk-${var.msk_cluster_name}"
  target_key_id = aws_kms_key.custom_msk_key[0].key_id
}

# kms key policy for encryption
data "aws_iam_policy_document" "custom_msk_kms_key_policy" {
  statement {
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:CreateGrant",
      "kms:DescribeKey"
    ]
    effect    = "Allow"
    resources = ["*"]
    principals {
      type        = "Service"
      identifiers = ["kafka.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["kafka.${var.region}.amazonaws.com"]
    }
  }
  statement {
    actions = [
      "kms:*",
    ]
    effect    = "Allow"
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_kms_key_policy" "custom_msk_key_policy" {
  count  = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  key_id = aws_kms_key.custom_msk_key[0].id
  policy = data.aws_iam_policy_document.custom_msk_kms_key_policy.json
}

resource "aws_msk_vpc_connection" "this" {
  authentication     = "SASL_IAM"
  target_cluster_arn = aws_msk_cluster.this.arn
  vpc_id             = var.vpc_id
  client_subnets     = var.aws_msk_vpc_connection_client_subnets
  security_groups    = var.aws_msk_vpc_connection_security_group
}

resource "aws_msk_serverless_cluster" "this" {
  count        = var.manage_msk_serverless_cluster ? 1 : 0
  cluster_name = var.msk_cluster_name

  vpc_config {
    subnet_ids         = var.msk_broker_node_client_subnets
    security_group_ids = var.msk_broker_node_security_group
  }

  client_authentication {
    sasl {
      iam {
        enabled = true
      }
    }
  }
}

resource "aws_msk_cluster_policy" "msk_cluster_policy" {
  cluster_arn = aws_msk_cluster.this.arn

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow"
      Principal = {
        "AWS" = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action = [
        "kafka:Describe*",
        "kafka:Get*",
        "kafka:CreateVpcConnection",
        "kafka:GetBootstrapBrokers",
      ]
      Resource = aws_msk_cluster.this.arn
    }]
  })
}



output "bootstrap_brokers_tls" {
  description = "TLS connection host:port pairs"
  value       = aws_msk_cluster.this.bootstrap_brokers_tls
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}


