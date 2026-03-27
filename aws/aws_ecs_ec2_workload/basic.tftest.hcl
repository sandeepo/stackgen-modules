variables {
  ecs_cluster_name     = "blushing-fox-y1h7am"
  region               = "us-west-2"
  cloud_map_service_id = "cloud-map-service-12345"

  image_id = "ami-0123456789abcdef0" // Sample AMI ID

  ecs_task_role_arn = "arn:aws:iam::123456789012:role/ecsTaskRole"

  min_size = 1

  max_size = 5

  desired_capacity = 1

  instance_type = "t2.micro"

  desired_count = 1

  service_name = "my-ecs-service"

  deployment_minimum_healthy_percent = 50

  deployment_maximum_percent = 200

  container_definitions = "[{\"name\": \"first\",\"image\": \"service-first\",\"cpu\": 10,\"memory\": 512}]"

  cpu = "1024"

  memory = "512"

  volume_name = "service-storage"

  host_path = "/ecs/service-storage"

  vpc_id = "vpc-123abc"

  subnet_ids = ["subnet-abc123", "subnet-def456"]

  enable_service_discovery = false

  security_groups          = ["sg-abc123", "sg-def456"]
  launch_template_version  = 1.0
  aws_security_group_name  = "ecs_aws_security_group_name"
  ecs_launch_template_name = "ecs_launch_template_name"

  ingress_rules = [
    {
      from_port   = 0,
      to_port     = 0,
      protocol    = "-1",
      self        = false,
      cidr_blocks = ["0.0.0.0/0"],
      description = "any"
    }
  ]

  egress_rules = [
    {
      from_port   = 0,
      to_port     = 0,
      protocol    = "-1",
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  enable_public_ip = false
}



run "validate" {
  command = plan

  assert {
    condition     = aws_ecs_service.ecs_service.name == "my-ecs-service"
    error_message = "ECS service name is not correct"
  }

}
