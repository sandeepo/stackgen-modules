#tftest.hcl
variables {
  parameter_name        = "example_param"
  env                   = "dev"
  region                = "us-east-1"
  parameter_type        = "SecureString"
  parameter_value       = "some_example_value"
  parameter_data_type   = "text"
  parameter_description = "description"
  parameter_pattern     = ""
  parameter_key_id      = ""
  tags                  = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_ssm_parameter.this.name == "example_param"
    error_message = "SSM parameter name is not correct"
  }

}
