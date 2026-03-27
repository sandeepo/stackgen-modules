#tftest.hcl
variables {
  env                               = "dev"
  region                            = "us-east-1"
  cluster_identifier                = "example-rd-cluster"
  rds_engine                        = "aurora-postgresql"
  rds_auto_pause                    = true
  rds_availability_zones            = ["us-west-2a"]
  rds_backup_retention_period       = 7
  rds_database_name                 = "testrdsdb"
  rds_db_subnet_group_name          = null
  rds_engine_mode                   = "serverless"
  rds_engine_version                = "13.12"
  rds_master_password               = "testpwdUser"
  rds_master_username               = "testuser"
  rds_max_capacity                  = 2
  rds_min_capacity                  = 2
  rds_preferred_backup_window       = null
  rds_preferred_maintenance_window  = null
  rds_storage_encrypted             = true
  security_groups                   = null
  use_custom_kms_key_for_encryption = true
  tags                              = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_rds_cluster.this.cluster_identifier == "example-rd-cluster"
    error_message = "SSM parameter name is not correct"
  }
}
