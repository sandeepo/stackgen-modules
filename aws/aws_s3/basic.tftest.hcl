#tftest.hcl
variables {
  region              = "us-east-2"
  env                 = "dev"
  bucket_name         = "test-template-bucket"
  enable_versioning   = true
  block_public_access = true
  sse_algorithm       = "aws:kms"
  bucket_policy       = ""
}

run "validate" {
  command = plan
  assert {
    condition     = aws_s3_bucket.this.bucket == "test-template-bucket"
    error_message = "bucket name is not correct"
  }
}
