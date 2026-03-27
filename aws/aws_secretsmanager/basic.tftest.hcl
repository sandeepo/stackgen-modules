#tftest.hcl
variables {
  secretsmanager_secret_name              = "tftest_example_secret"
  env                                     = "dev"
  region                                  = "us-east-1"
  secretsmanager_description              = null
  secretsmanager_secret_string            = "some_example_value"
  secretsmanager_recovery_window_in_days  = 0
  secretsmanager_version_stages           = null
  secretsmanager_rotation_lambda_arn      = null
  secretsmanager_automatically_after_days = null
  secret_encryption_use_custom_kms_key    = false
  tags                                    = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_secretsmanager_secret.this.name == "tftest_example_secret"
    error_message = "secretsmanager secret name is not correct"
  }

  assert {
    condition     = aws_secretsmanager_secret_version.this.secret_string == "some_example_value"
    error_message = "secretsmanager secret string is not correct"
  }

  assert {
    condition     = aws_secretsmanager_secret.this.recovery_window_in_days == 0
    error_message = "secretsmanager secret name is not correct"
  }

}
