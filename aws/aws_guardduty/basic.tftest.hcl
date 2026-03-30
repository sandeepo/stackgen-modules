variables {
  enable_guardduty              = true
  enable_s3_protection          = true
  enable_rds_protection         = true
  enable_lambda_protection      = true
  enable_malware_protection     = true
  enable_kubernetes_protection  = true
  enable_eks_runtime_monitoring = true
  enable_ecs_runtime_monitoring = true
  enable_ec2_runtime_monitoring = true
  manage_eks_addon              = false
  manage_ecs_agent              = false
  manage_ec2_agent              = false
  enable_snapshot_retention     = false
  finding_publishing_frequency  = "FIFTEEN_MINUTES"
  tags = {
    Environment = "test"
  }
}

run "test_defaults" {
  command = plan

  assert {
    condition     = aws_guardduty_detector.this.enable == true
    error_message = "GuardDuty detector should be enabled."
  }

  assert {
    condition     = aws_guardduty_detector.this.finding_publishing_frequency == "FIFTEEN_MINUTES"
    error_message = "Finding publishing frequency should be FIFTEEN_MINUTES."
  }

  assert {
    condition     = length(aws_guardduty_detector_feature.s3_protection) == 1
    error_message = "S3 protection feature should be created when enabled."
  }

  assert {
    condition     = length(aws_guardduty_detector_feature.ebs_protection) == 1
    error_message = "EBS malware protection feature should be created when enabled."
  }

  assert {
    condition     = output.guardduty_detector != null
    error_message = "GuardDuty detector output should not be null."
  }
}
