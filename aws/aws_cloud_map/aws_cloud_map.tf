resource "aws_service_discovery_private_dns_namespace" "ecs_cloud_map_namespace" {
  name        = var.cloud_map_namespace_name
  vpc         = var.vpc_id
  description = "Private DNS Namespace for ECS services"
}

resource "aws_service_discovery_service" "ecs_cloud_map_namespace" {
  name = var.service_name
  tags = var.tags

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.ecs_cloud_map_namespace.id

    dns_records {
      type = var.dns_record_type
      ttl  = var.dns_record_ttl
    }
  }
}