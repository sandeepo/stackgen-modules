variables {
  # Basic configuration
  region = "us-east-1"
  name   = "mysql-migration"

  # Subnet and security configuration
  subnet_ids         = ["subnet-123456", "subnet-123456"]
  security_group_ids = ["sg-123456"]

  # Replication instance configuration
  replication_instance_class   = "dms.t3.micro"
  allocated_storage            = 50
  multi_az                     = false
  publicly_accessible          = false
  apply_immediately            = true
  auto_minor_version_upgrade   = true
  allow_major_version_upgrade  = false
  preferred_maintenance_window = "sun:10:00-sun:14:00"

  # Source endpoint (first MySQL database)
  source_engine_name                 = "mysql"
  source_server_name                 = "source.example.internal" # Replace with actual endpoint
  source_port                        = 3306
  source_database_name               = "mydatabase"
  source_username                    = "admin"
  source_password                    = "testpassword!"
  source_ssl_mode                    = "none"
  source_extra_connection_attributes = ""
  # Target endpoint (second MySQL database)
  target_engine_name                 = "mysql"
  target_server_name                 = "source.example.internal"
  target_port                        = 3306
  target_database_name               = "newdatabase2"
  target_username                    = "admin"
  target_password                    = "newpassword!"
  target_ssl_mode                    = "none"
  target_extra_connection_attributes = ""

  # Replication task configuration
  migration_type         = "full-load-and-cdc"
  table_mappings         = "{\"rules\":[{\"rule-type\":\"selection\",\"rule-id\":\"1\",\"rule-name\":\"include-all-tables\",\"object-locator\":{\"schema-name\":\"%\",\"table-name\":\"%\"},\"rule-action\":\"include\"}]}"
  start_replication_task = true

  # Tags
  tags = {
    Environment = "development"
    Managed_by  = "terraform"
    Purpose     = "Database Migration"
  }


}

run "test" {
  command = plan
  assert {
    condition     = aws_dms_replication_task.this.replication_task_id != ""
    error_message = "The test for the AWS DMS composite resource did not pass."
  }
}