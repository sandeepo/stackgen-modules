variables {
  region                = "us-west-2"
  ami                   = "ami-q1234567890"
  instance_type         = "t2.micro"
  security_group_ids    = null
  key_name              = ""
  name                  = "example-ec2-instance"
  subnet_id             = "subnet-00000000000000000"
  root_volume_type      = "gp2"
  root_volume_size      = 30
  root_volume_encrypted = true
  ebs_device_name       = "/dev/sdf"
  ebs_volume_type       = "gp2"
  ebs_volume_size       = 50
  ebs_volume_encrypted  = true
  enable_public_ip      = false
  user_data             = "echo 'Hello, World!'"
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }
}

run "test" {
  command = plan
  assert {
    condition     = aws_instance.this.instance_type == "t2.micro"
    error_message = "The test for the AWS EC2 instance did not pass."
  }
}
