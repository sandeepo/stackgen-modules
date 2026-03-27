variables {
  region = "us-east-2"
  private_subnet_ids = [
    "subnet-12345676789",
    "subnet-12345676789"
  ]
  public_subnet_ids = [
    "subnet-12345676789",
    "subnet-12345676789"
  ]
  ecs_task_image_url        = "ghcr.io/appcd-dev/dogeapi/dogeapi:latest"
  ecs_task_container_name   = "dogeapi"
  ecs_task_container_cpu    = 256
  ecs_task_container_memory = 512
  ecs_task_container_port   = 8000
  ecs_service_name          = "dogeapi"
  ecs_cluster_name          = "cuddly-bird-c5in2u"
  environment_variables = {
    "ENVIRONMENT"                 = "dev",
    "TESTING"                     = "0",
    "DATABASE_URL"                = "sqlite:////var/run/dogeapi/dogeapi.sqlite",
    "SECRET_KEY"                  = "dev",
    "ACCESS_TOKEN_EXPIRE_MINUTES" = "30"
  }
  create_ingress_alb = true
  internal_alb       = false
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }
  protocol          = "HTTP"
  cpu_architecture  = "X86_64"
  task_role_arn     = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  health_check_path = "/"
}

provider "aws" {
  region = var.region
}


run "validate" {
  command = plan

  assert {
    condition     = aws_ecs_service.this.name == "dogeapi"
    error_message = "ECS service name is not correct"
  }

}
