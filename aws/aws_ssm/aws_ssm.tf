resource "aws_ssm_parameter" "this" {
  name            = var.parameter_name
  type            = var.parameter_type
  value           = var.parameter_value
  tags            = var.tags
  tier            = var.parameter_tier
  description     = var.parameter_description
  data_type       = var.parameter_data_type
  allowed_pattern = var.parameter_pattern
  key_id          = var.parameter_key_id
}


