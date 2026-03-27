#tftest.hcl
variables {
  name        = "tftest_example_security_group"
  env         = "dev"
  region      = "us-east-1"
  description = "some example description"
  vpc_id      = "vpc-11234567678"
  ingress = [{
    description = "test security group"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_ipv4   = "0.0.0.0/0"
    },
    {
      description = "test security group second"
      from_port   = 8080
      to_port     = 8080
      protocol    = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
  }]
  egress = [{
    description = "test security group egress"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_ipv4   = "0.0.0.0/0"
  }]
}

run "validate" {
  command = plan
  assert {
    condition     = aws_security_group.this.name == "tftest_example_security_group"
    error_message = "security group name is not correct"
  }
}
