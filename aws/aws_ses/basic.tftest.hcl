variables {
  domain      = "example.com"
  region      = "us-east-1"
  dkim_tokens = ["mocked_token_1", "mocked_token_2", "mocked_token_3"]
}

run "test" {
  command = plan
  assert {
    condition     = aws_ses_domain_identity.verification.domain == "example.com"
    error_message = "The test for aws_ses did not pass"
  }
}
