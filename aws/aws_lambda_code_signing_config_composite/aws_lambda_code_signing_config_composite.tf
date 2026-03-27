resource "aws_signer_signing_profile" "this" {
  platform_id = var.platform_id

  signature_validity_period {
    type  = var.signature_validity_period_type
    value = var.signature_validity_period_value
  }
  tags = var.tags
}

resource "aws_lambda_code_signing_config" "this" {
  allowed_publishers {
    # Specify ARNs of AWS Signer signing profiles
    signing_profile_version_arns = [
      aws_signer_signing_profile.this.arn
    ]
  }
  description = var.description
  # Define code signing policies
  policies {
    untrusted_artifact_on_deployment = var.untrusted_artifact_on_deployment
  }
}
