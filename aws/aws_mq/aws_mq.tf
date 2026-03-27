resource "aws_mq_broker" "this" {
  broker_name        = var.aws_mq_broker_name
  engine_type        = var.aws_mq_broker_engine_type
  engine_version     = var.aws_mq_broker_engine_version
  host_instance_type = var.aws_mq_broker_host_instance_type
  user {
    username       = var.aws_mq_broker_username
    password       = var.aws_mq_broker_password
    console_access = var.enable_console_access_to_user
    groups         = var.user_groups
  }

  apply_immediately       = var.aws_mq_broker_apply_immediately
  authentication_strategy = var.aws_mq_broker_authentication_strategy

  configuration {
    id       = aws_mq_configuration.this.id
    revision = aws_mq_configuration.this.latest_revision
  }

  auto_minor_version_upgrade = var.aws_mq_broker_auto_minor_version_upgrade
  deployment_mode            = var.aws_mq_broker_deployment_mode
  encryption_options {
    kms_key_id        = var.encryption_at_rest_use_custom_kms_key ? aws_kms_key.custom_mq_key[0].arn : null
    use_aws_owned_key = !var.encryption_at_rest_use_custom_kms_key
  }

  dynamic "ldap_server_metadata" {
    for_each = var.aws_mq_broker_authentication_strategy == "ldap" ? [1] : []
    content {
      hosts                    = var.ldap_hosts
      role_base                = var.ldap_role_base
      role_name                = var.ldap_role_name
      role_search_matching     = var.ldap_role_search_matching
      role_search_subtree      = var.ldap_role_search_subtree
      service_account_password = var.ldap_service_account_password
      service_account_username = var.ldap_service_account_username
      user_base                = var.ldap_user_base
      user_role_name           = var.ldap_user_role_name
      user_search_matching     = var.ldap_user_search_matching
      user_search_subtree      = var.ldap_user_search_subtree
    }
  }

  logs {
    audit   = var.enable_audit_log
    general = var.enable_general_log
  }
  maintenance_window_start_time {
    day_of_week = var.day_of_week_for_maintenance_window
    time_of_day = var.time_of_day_for_maintenance_window
    time_zone   = var.time_zone_for_maintenance_window
  }

  publicly_accessible = var.aws_mq_broker_publicly_accessible
  security_groups     = var.security_groups
  subnet_ids          = var.subnet_ids
  storage_type        = var.aws_mq_broker_storage_type

  tags = var.tags
}

resource "aws_mq_configuration" "this" {
  description    = "Broker configuartion for ${var.aws_mq_broker_name}"
  name           = "${var.aws_mq_broker_name}-config"
  engine_type    = var.aws_mq_broker_engine_type
  engine_version = var.aws_mq_broker_engine_version

  data                    = var.aws_mq_configuration_data
  authentication_strategy = var.aws_mq_broker_authentication_strategy
  tags                    = {}
}

data "aws_iam_policy_document" "custom_mq_key_policy" {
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
      identifiers = ["mq.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["mq.${var.region}.amazonaws.com"]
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


data "aws_caller_identity" "current" {}

resource "aws_kms_key" "custom_mq_key" {
  count               = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  description         = "Custom KMS key of mq broker for encryption at rest"
  enable_key_rotation = true
}

resource "aws_kms_alias" "alias" {
  count         = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  name          = "alias/mq-${var.aws_mq_broker_name}"
  target_key_id = aws_kms_key.custom_mq_key[0].key_id
}

resource "aws_kms_key_policy" "custom_mq_key_policy" {
  count  = var.encryption_at_rest_use_custom_kms_key ? 1 : 0
  key_id = aws_kms_key.custom_mq_key[0].id
  policy = data.aws_iam_policy_document.custom_mq_key_policy.json
}



