variables {
  name           = "test-web-acl"
  description    = "Test Web ACL"
  scope          = "REGIONAL"
  default_action = "allow"
  visibility_config = {
    cloudwatch_metrics_enabled = true
    metric_name                = "test-web-acl"
    sampled_requests_enabled   = true
  }
  managed_rule_groups       = []
  custom_rules              = []
  association_resource_arns = []
  logging_configuration     = null
  token_domains             = null
  tags = {
    Environment = "test"
  }
}

run "test_defaults" {
  command = plan

  assert {
    condition     = aws_wafv2_web_acl.this.name == "test-web-acl"
    error_message = "Web ACL name should match the provided variable."
  }

  assert {
    condition     = aws_wafv2_web_acl.this.scope == "REGIONAL"
    error_message = "Web ACL scope should be REGIONAL."
  }

  assert {
    condition     = output.web_acl_arn != null
    error_message = "Web ACL ARN output should not be null."
  }
}
