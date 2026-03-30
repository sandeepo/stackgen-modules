resource "aws_guardduty_detector" "this" {
  enable                       = var.enable_guardduty
  finding_publishing_frequency = var.finding_publishing_frequency
  tags                         = var.tags
}

resource "aws_guardduty_detector_feature" "s3_protection" {
  count = var.enable_guardduty && var.enable_s3_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "S3_DATA_EVENTS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "rds_protection" {
  count = var.enable_guardduty && var.enable_rds_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "RDS_LOGIN_EVENTS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "lambda_protection" {
  count = var.enable_guardduty && var.enable_lambda_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "LAMBDA_NETWORK_LOGS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "kubernetes_protection" {
  count = var.enable_guardduty && var.enable_kubernetes_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "EKS_AUDIT_LOGS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "eks_runtime_monitoring" {
  count = var.enable_guardduty && var.enable_eks_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "RUNTIME_MONITORING"
  status      = "ENABLED"

  additional_configuration {
    name   = "EKS_ADDON_MANAGEMENT"
    status = var.enable_eks_runtime_monitoring && var.manage_eks_addon ? "ENABLED" : "DISABLED"
  }
}

resource "aws_guardduty_detector_feature" "ecs_runtime_monitoring" {
  count = var.enable_guardduty && var.enable_ecs_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "RUNTIME_MONITORING"
  status      = "ENABLED"

  additional_configuration {
    name   = "ECS_FARGATE_AGENT_MANAGEMENT"
    status = var.enable_ecs_runtime_monitoring && var.manage_ecs_agent ? "ENABLED" : "DISABLED"
  }
}

resource "aws_guardduty_detector_feature" "ec2_runtime_monitoring" {
  count = var.enable_guardduty && var.enable_ec2_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "RUNTIME_MONITORING"
  status      = "ENABLED"

  additional_configuration {
    name   = "EC2_AGENT_MANAGEMENT"
    status = var.enable_ec2_runtime_monitoring && var.manage_ec2_agent ? "ENABLED" : "DISABLED"
  }
}

resource "aws_guardduty_detector_feature" "ebs_protection" {
  count = var.enable_guardduty && var.enable_malware_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "EBS_MALWARE_PROTECTION"
  status      = "ENABLED"
}
