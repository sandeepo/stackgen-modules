variables {
  description         = "test"
  enable_key_rotation = true
  alias               = "test-alias"
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }

}

provider "aws" {
  region = "us-west-1"
}


run "validate" {
  command = plan
  assert {
    condition     = aws_kms_alias.this.name == "alias/test-alias"
    error_message = "AWS KMS alias name is not correct"
  }

}
