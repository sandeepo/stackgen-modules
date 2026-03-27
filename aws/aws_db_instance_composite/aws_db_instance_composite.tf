resource "aws_db_instance" "this" {
  allocated_storage               = var.allocated_storage
  allow_major_version_upgrade     = var.allow_major_version_upgrade
  auto_minor_version_upgrade      = var.auto_minor_version_upgrade
  availability_zone               = var.availability_zone
  backup_retention_period         = var.backup_retention_period
  db_name                         = var.db_name
  db_subnet_group_name            = var.db_subnet_group_name
  deletion_protection             = var.deletion_protection
  enabled_cloudwatch_logs_exports = length(var.enabled_cloudwatch_logs_exports) == 0 ? null : var.enabled_cloudwatch_logs_exports
  engine                          = var.engine
  engine_version                  = var.engine_version
  final_snapshot_identifier       = var.db_name
  instance_class                  = var.instance_class
  iops                            = var.iops == 0 ? null : var.iops
  kms_key_id                      = var.kms_key_id
  manage_master_user_password     = var.manage_master_user_password
  max_allocated_storage           = var.max_allocated_storage == 0 ? null : var.max_allocated_storage
  multi_az                        = var.multi_az
  option_group_name               = var.option_group_name
  parameter_group_name            = var.parameter_group_name
  password                        = var.password
  performance_insights_enabled    = var.performance_insights_enabled
  port                            = var.port
  publicly_accessible             = var.publicly_accessible

  storage_type           = var.storage_type
  storage_throughput     = var.storage_throughput
  storage_encrypted      = var.storage_encrypted
  tags                   = var.tags
  username               = var.username
  vpc_security_group_ids = var.vpc_security_group_ids
}
