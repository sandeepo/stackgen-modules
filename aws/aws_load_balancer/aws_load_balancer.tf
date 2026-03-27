resource "aws_lb" "this" {
  name                             = var.name
  internal                         = var.internal
  load_balancer_type               = var.load_balancer_type
  security_groups                  = var.security_groups
  subnets                          = var.subnets
  enable_deletion_protection       = var.enable_deletion_protection
  enable_cross_zone_load_balancing = var.enable_cross_zone_load_balancing
  tags                             = var.tags
  enable_http2                     = var.enable_http2

  dynamic "access_logs" {
    for_each = var.access_logs
    content {
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
      enabled = access_logs.value.enabled
    }
  }

  dynamic "connection_logs" {
    for_each = var.connection_logs
    content {
      bucket  = connection_logs.value.bucket
      prefix  = connection_logs.value.prefix
      enabled = connection_logs.value.enabled
    }
  }
}

resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  port              = var.listener_port
  protocol          = var.listener_protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

resource "aws_lb_target_group" "this" {
  name             = var.target_group_name
  port             = var.target_group_port
  protocol         = var.target_group_protocol
  protocol_version = var.target_group_protocol_version
  target_type      = var.target_type
  vpc_id           = var.vpc_id
}

resource "aws_lb_target_group_attachment" "this" {
  target_group_arn  = aws_lb_target_group.this.arn
  target_id         = var.target_id
  availability_zone = var.availability_zone
  port              = aws_lb_target_group.this.port
}



