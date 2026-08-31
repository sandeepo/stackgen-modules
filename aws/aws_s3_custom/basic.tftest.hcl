#tftest.hcl
variables {
  region              = "us-east-2"
  bucket_name         = "test-custom-s3-bucket"
  enable_versioning   = true
  block_public_access = true
  sse_algorithm       = "AES256"
}

run "validate" {
  command = plan
  assert {
    condition     = aws_s3_bucket.this.bucket == "test-custom-s3-bucket"
    error_message = "bucket name is not correct"
  }
}
