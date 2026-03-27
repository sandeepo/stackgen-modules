variables {
  ami                       = "ami-12345678"
  instance_type             = "t2.micro"
  security_groups           = ["sg-01234567"]
  key_name                  = "my-key-pair"
  min_size                  = 1
  max_size                  = 3
  desired_capacity          = 2
  vpc_zone_identifier       = ["subnet-12345678"]
  target_group_arns         = ["arn:aws:elasticloadbalancing:region:account-id:targetgroup/my-target-group"]
  enable_public_ip          = false
  health_check_type         = "EC2"
  health_check_grace_period = 300
  region                    = "us-west-2"
  launch_template_version   = "1.1"
  tags = [
    {
      key                 = "Name"
      value               = "my-instance"
      propagate_at_launch = true
    },
    {
      key                 = "Environment"
      value               = "dev"
      propagate_at_launch = false
    }
  ]
}

run "test" {
  command = plan
  assert {
    condition     = aws_autoscaling_group.this.desired_capacity == 2
    error_message = "The test for the AWS EC2 instance did not pass."
  }
}
