resource "aws_dms_replication_subnet_group" "this" {
  replication_subnet_group_id          = "${var.name}-subnet-group"
  replication_subnet_group_description = "DMS subnet group for ${var.name}"
  subnet_ids                           = var.subnet_ids
  tags                                 = var.tags
}

resource "aws_dms_replication_instance" "this" {
  replication_instance_id      = "${var.name}-instance"
  replication_instance_class   = var.replication_instance_class
  allocated_storage            = var.allocated_storage
  replication_subnet_group_id  = aws_dms_replication_subnet_group.this.id
  vpc_security_group_ids       = var.security_group_ids
  availability_zone            = var.availability_zone
  engine_version               = var.engine_version
  multi_az                     = var.multi_az
  publicly_accessible          = var.publicly_accessible
  apply_immediately            = var.apply_immediately
  auto_minor_version_upgrade   = var.auto_minor_version_upgrade
  allow_major_version_upgrade  = var.allow_major_version_upgrade
  preferred_maintenance_window = var.preferred_maintenance_window
  tags                         = var.tags
}

resource "aws_dms_endpoint" "source" {
  endpoint_id                 = "${var.name}-source"
  endpoint_type               = "source"
  engine_name                 = var.source_engine_name
  server_name                 = var.source_server_name
  port                        = var.source_port
  database_name               = var.source_database_name
  username                    = var.source_username
  password                    = var.source_password
  ssl_mode                    = var.source_ssl_mode
  extra_connection_attributes = var.source_extra_connection_attributes
  tags                        = var.tags
}

resource "aws_dms_endpoint" "target" {
  endpoint_id                 = "${var.name}-target"
  endpoint_type               = "target"
  engine_name                 = var.target_engine_name
  server_name                 = var.target_server_name
  port                        = var.target_port
  database_name               = var.target_database_name
  username                    = var.target_username
  password                    = var.target_password
  ssl_mode                    = var.target_ssl_mode
  extra_connection_attributes = var.target_extra_connection_attributes
  tags                        = var.tags
}

resource "aws_dms_replication_task" "this" {
  replication_task_id       = "${var.name}-task"
  migration_type            = var.migration_type
  replication_instance_arn  = aws_dms_replication_instance.this.replication_instance_arn
  source_endpoint_arn       = aws_dms_endpoint.source.endpoint_arn
  target_endpoint_arn       = aws_dms_endpoint.target.endpoint_arn
  table_mappings            = var.table_mappings
  replication_task_settings = var.replication_task_settings
  start_replication_task    = var.start_replication_task
  tags                      = var.tags
}
