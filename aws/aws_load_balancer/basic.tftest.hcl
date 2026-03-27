variables {
  region             = "us-west-2"
  name               = "test-lb"
  internal           = false
  load_balancer_type = "application"
  security_group     = []
  subnets = [
    "subnet-1234567890",
    "subnet-1234567890"
  ]
  enable_deletion_protection       = false
  enable_cross_zone_load_balancing = true
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }
  security_groups = ["sg-00000000000000000"]
  enable_http2    = true
  access_logs = [
    {
      bucket  = "example-tftest-alb-logs-bucket"
      prefix  = ""
      enabled = true
    }
  ]
  connection_logs = [
    {
      bucket  = "example-tftest-alb-logs-bucket"
      prefix  = ""
      enabled = true
    }
  ]

  listener_port     = 80
  listener_protocol = "HTTP"


  target_group_name             = "test-tg"
  target_group_port             = 80
  target_group_protocol         = "HTTP"
  target_group_protocol_version = "HTTP2"
  target_type                   = "instance"
  vpc_id                        = "vpc-1234567890"

  target_id         = "i-1234567890"
  availability_zone = "us-west-2a"
}

run "validate" {
  command = plan
  assert {
    condition     = aws_lb.this.name == "test-lb"
    error_message = "AWS LB did not create successfully"
  }
}
