variables {
  description                      = "something"
  region                           = "us-west-2"
  platform_id                      = "AWSLambda-SHA384-ECDSA"
  signature_validity_period_type   = "DAYS"
  signature_validity_period_value  = 1
  tags                             = {}
  untrusted_artifact_on_deployment = "Warn"

}
run "test" {
  command = plan
  assert {
    condition     = aws_lambda_code_signing_config.this.description != null
    error_message = "aws_lambda_code_signing_config was not succesful"
  }
}
