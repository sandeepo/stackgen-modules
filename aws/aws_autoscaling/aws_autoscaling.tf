# Create launch template
resource "aws_launch_template" "this" {
  image_id      = var.ami
  instance_type = var.instance_type
  key_name      = var.key_name
  network_interfaces {
    associate_public_ip_address = var.enable_public_ip # Manage public IP assignment
    security_groups             = var.security_groups
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create autoscaling group
resource "aws_autoscaling_group" "this" {
  launch_template {
    id      = aws_launch_template.this.id
    version = var.launch_template_version
  }
  min_size                  = var.min_size
  max_size                  = var.max_size
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.vpc_zone_identifier
  health_check_type         = var.health_check_type
  health_check_grace_period = var.health_check_type == "ELB" ? var.health_check_grace_period : null

  # Attach ASG instances to the Target Group
  target_group_arns = var.target_group_arns
  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.value.key
      propagate_at_launch = tag.value.propagate_at_launch
      value               = tag.value.value
    }
  }
}
