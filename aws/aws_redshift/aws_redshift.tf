resource "aws_redshift_cluster" "this" {
  cluster_identifier                   = var.cluster_identifier
  node_type                            = var.node_type
  database_name                        = var.database_name
  cluster_type                         = var.cluster_type
  master_username                      = var.master_username
  manage_master_password               = true
  master_password_secret_kms_key_id    = var.secret_encryption_use_custom_kms_key ? aws_kms_key.custom_redshift_secret_kms_key[0].key_id : null
  vpc_security_group_ids               = var.vpc_security_group_ids
  cluster_subnet_group_name            = length(var.subnet_ids) > 0 && var.cluster_subnet_group_name != null ? var.cluster_subnet_group_name : null
  availability_zone                    = var.availability_zone
  availability_zone_relocation_enabled = var.enable_availability_zone_relocation
  preferred_maintenance_window         = var.preferred_maintenance_window
  automated_snapshot_retention_period  = var.automated_snapshot_retention_period
  port                                 = var.port
  cluster_version                      = var.cluster_version
  allow_version_upgrade                = var.allow_version_upgrade
  apply_immediately                    = var.apply_immediately
  number_of_nodes                      = var.number_of_nodes
  publicly_accessible                  = var.publicly_accessible
  enhanced_vpc_routing                 = var.enhanced_vpc_routing
  encrypted                            = var.enable_encryption
  kms_key_id                           = var.enable_encryption ? aws_kms_key.custom_redshift_key[0].arn : null
  elastic_ip                           = var.elastic_ip


  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.final_snapshot_identifier

  iam_roles                        = var.iam_roles
  maintenance_track_name           = var.maintenance_track_name
  manual_snapshot_retention_period = var.manual_snapshot_retention_period
  tags                             = var.tags
}

resource "aws_redshift_logging" "this" {
  count                = var.enable_logging ? 1 : 0
  cluster_identifier   = aws_redshift_cluster.this.cluster_identifier
  log_destination_type = "cloudwatch"
  log_exports          = ["connectionlog", "userlog", "useractivitylog"]
}

resource "aws_redshift_cluster_snapshot" "this" {
  cluster_identifier               = aws_redshift_cluster.this.cluster_identifier
  snapshot_identifier              = var.snapshot_identifier
  manual_snapshot_retention_period = var.manual_snapshot_retention_period
  tags = {
    Region = var.region
  }
}

resource "aws_redshift_authentication_profile" "this" {
  count                          = var.add_authentication_profile ? 1 : 0
  authentication_profile_name    = var.authentication_profile_name
  authentication_profile_content = var.authentication_profile_content
}

resource "aws_redshift_snapshot_schedule" "this" {
  count       = var.snapshot_schedule_identifier != "" && length(var.snapshot_schedule_definitions) > 0 ? 1 : 0
  identifier  = var.snapshot_schedule_identifier
  definitions = var.snapshot_schedule_definitions
}
resource "aws_redshift_snapshot_schedule_association" "this" {
  count               = var.snapshot_schedule_identifier != "" && length(var.snapshot_schedule_definitions) > 0 ? 1 : 0
  cluster_identifier  = aws_redshift_cluster.this.id
  schedule_identifier = aws_redshift_snapshot_schedule.this[0].id
}


resource "aws_redshift_resource_policy" "this" {
  resource_arn = aws_redshift_cluster.this.cluster_namespace_arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action   = var.resources_policy_actions
      Resource = aws_redshift_cluster.this.cluster_namespace_arn
    }]
  })
}

resource "aws_redshift_cluster_iam_roles" "this" {
  count              = length(var.iam_roles) > 0 ? 1 : 0
  cluster_identifier = aws_redshift_cluster.this.cluster_identifier
  iam_role_arns      = var.iam_roles
}

resource "aws_redshift_usage_limit" "this" {
  cluster_identifier = aws_redshift_cluster.this.id
  feature_type       = var.feature_type_to_limit
  limit_type         = var.limit_type
  amount             = var.usage_limit_amount
  breach_action      = var.usage_breach_action
  period             = var.usage_period
}

resource "aws_redshift_subnet_group" "this" {
  count      = var.subnet_ids != null && var.cluster_subnet_group_name != null ? 1 : 0
  name       = var.cluster_subnet_group_name
  subnet_ids = var.subnet_ids
}

resource "aws_kms_key" "custom_redshift_key" {
  count               = var.enable_encryption ? 1 : 0
  description         = "Custom KMS key of redshift cluster for encryption at rest"
  enable_key_rotation = true
}

resource "aws_kms_alias" "custom_redshift_key_alias" {
  count         = var.enable_encryption ? 1 : 0
  name          = "alias/redshift-${var.cluster_identifier}"
  target_key_id = aws_kms_key.custom_redshift_key[0].key_id
}

data "aws_iam_policy_document" "custom_redshift_key_policy" {
  statement {
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:CreateGrant",
      "kms:DescribeKey",
      "kms:GenerateDataKey",
      "kms:GetKeyPolicy",
      "kms:ListAliases",
      "kms:ListGrants",
      "kms:RevokeGrant",
      "kms:ListKeys"
    ]
    effect    = "Allow"
    resources = ["*"]
    principals {
      type        = "Service"
      identifiers = ["redshift.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["redshift.${var.region}.amazonaws.com"]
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

resource "aws_kms_key_policy" "custom_redshift_key_policy" {
  count  = var.enable_encryption ? 1 : 0
  key_id = aws_kms_key.custom_redshift_key[0].id
  policy = data.aws_iam_policy_document.custom_redshift_key_policy.json
}
data "aws_caller_identity" "current" {}


data "aws_iam_policy_document" "custom_redshift_secret_kms_key_policy" {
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
      identifiers = ["secretsmanager.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${var.region}.amazonaws.com"]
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

resource "aws_kms_key" "custom_redshift_secret_kms_key" {
  count               = var.secret_encryption_use_custom_kms_key ? 1 : 0
  description         = "Custom KMS key for redshift password secret encryption"
  enable_key_rotation = true
}

resource "aws_kms_alias" "custom_redshift_secret_kms_key_alias" {
  count         = var.secret_encryption_use_custom_kms_key ? 1 : 0
  name          = "alias/secretsmanager-${var.cluster_identifier}"
  target_key_id = aws_kms_key.custom_redshift_secret_kms_key[0].key_id
}

resource "aws_kms_key_policy" "custom_redshift_secret_key_policy" {
  count  = var.secret_encryption_use_custom_kms_key ? 1 : 0
  key_id = aws_kms_key.custom_redshift_secret_kms_key[0].id
  policy = data.aws_iam_policy_document.custom_redshift_secret_kms_key_policy.json
}




