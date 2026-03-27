variables {
  region               = "us-west-2"
  force_delete         = false
  image_tag_mutability = "MUTABLE"
  name                 = "ecr"
  tags                 = {}
  encryption_type      = "AES256"
  kms_key              = ""
  scan_on_push         = false
  repository_policy    = ""
  lifecycle_policy     = ""
}
run "test" {
  command = apply
  assert {
    condition     = aws_ecr_repository.this.name != null
    error_message = "aws_ecr was not succesful"
  }
}
