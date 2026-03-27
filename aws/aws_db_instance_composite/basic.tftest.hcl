run "aws_db_instance" {
  command = plan

  variables {
    # Region configuration
    region = "us-east-1"

    # Required variables
    instance_class = "db.t3.micro"

    # Database configuration
    engine               = "mysql"
    engine_version       = "8.0"
    db_name              = "myapp"
    db_subnet_group_name = null
    username             = "admin"

    # Authentication - choose one approach
    manage_master_user_password = true
    password                    = null # Set to null when using manage_master_user_password

    # Storage configuration
    allocated_storage     = 400
    availability_zone     = null # Let AWS choose automatically
    max_allocated_storage = 450
    storage_type          = "gp3"
    storage_throughput    = 500
    iops                  = 12000

    # Security and encryption
    storage_encrypted      = true
    kms_key_id             = null # Uses default AWS managed key
    vpc_security_group_ids = null # Replace with your security group IDs when available

    # Database configuration
    option_group_name    = null # Uses default option group
    parameter_group_name = null # Uses default parameter group
    port                 = null # Uses default port for the engine (3306 for MySQL)

    # Network and security
    publicly_accessible = false

    # Backup and maintenance
    backup_retention_period     = 7
    auto_minor_version_upgrade  = true
    allow_major_version_upgrade = false
    deletion_protection         = false

    # Multi-AZ for production workloads
    multi_az = false

    # Monitoring
    enabled_cloudwatch_logs_exports = ["audit", "slowquery"]
    performance_insights_enabled    = false

    # Tags
    tags = {
      Name        = "my-rds-instance"
      Environment = "development"
      Project     = "myapp"
      ManagedBy   = "terraform"
    }

  }

  assert {
    condition     = aws_db_instance.this.db_name == "myapp"
    error_message = "DB instance identifier should be example-db-instance"
  }
}