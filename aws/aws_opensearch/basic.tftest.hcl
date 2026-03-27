variables {
  region                                = "us-east-2"
  env                                   = "test"
  domain_name                           = "test-domain"
  engine_version                        = "OpenSearch_2.9"
  encryption_at_rest_use_custom_kms_key = false
  custom_kms_key_alias                  = "test-custom-es-key"
  enforce_https                         = true
  tls_security_policy                   = "Policy-Min-TLS-1-2-2019-07"
  create_tls_certificate                = true
  tls_certificate_domain_name           = "test.example.com"
  publish_to_cloudwatch                 = true
  node_to_node_encryption_enabled       = true
  encryption_at_rest_enabled            = true
  enable_access_policies                = true
  create_service_linked_role            = false
  allowed_ip_range                      = "45.0.56.0/24"
  tags                                  = {}

  advanced_options = {
    "rest.action.multi.allow_explicit_index" = "true"
  }
}

run "validate" {

  command = plan
  assert {
    condition     = aws_opensearch_domain.this.domain_name == "test-domain"
    error_message = "OpenSearch domain name is not correct"
  }

}
