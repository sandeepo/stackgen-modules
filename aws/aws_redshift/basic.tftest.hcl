#tftest.hcl
variables {
  region                               = "us-east-1"
  env                                  = "test"
  cluster_identifier                   = "master-test-redshift-cluster"
  node_type                            = "dc2.large"
  database_name                        = "test_db"
  cluster_type                         = "single-node"
  master_username                      = "mastertestuser"
  vpc_security_group_ids               = null
  availability_zone                    = null
  enable_availability_zone_relocation  = false
  preferred_maintenance_window         = null
  automated_snapshot_retention_period  = 1
  port                                 = 5439
  cluster_version                      = null
  allow_version_upgrade                = false
  apply_immediately                    = false
  number_of_nodes                      = 1
  enable_encryption                    = true
  enhanced_vpc_routing                 = true
  elastic_ip                           = null
  skip_final_snapshot                  = true
  final_snapshot_identifier            = "delete-before"
  enable_logging                       = true
  maintenance_track_name               = "current"
  manual_snapshot_retention_period     = 1
  iam_roles                            = []
  snapshot_identifier                  = "master-test-snapshot-identifier"
  add_authentication_profile           = true
  authentication_profile_name          = "master-test-redshift-profile"
  authentication_profile_content       = <<JSON
  {
      "AllowDBUserOverride" : "1",
      "Client_ID"           : "ExampleClientID",
      "App_ID"              : "example"
    }
    JSON
  snapshot_schedule_identifier         = "master-test-snapshot-schedule-identifier"
  snapshot_schedule_definitions        = ["rate(12 hours)"]
  usage_limit_amount                   = 60
  feature_type_to_limit                = "concurrency-scaling"
  limit_type                           = "time"
  usage_period                         = "monthly"
  usage_breach_action                  = "log"
  cluster_subnet_group_name            = "test-subnet-grp"
  subnet_ids                           = []
  resources_policy_actions             = ["redshift:CreateInboundIntegration"]
  secret_encryption_use_custom_kms_key = true
  tags                                 = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_redshift_cluster.this.cluster_identifier == "master-test-redshift-cluster"
    error_message = "Redshift cluster identifier is not correct"
  }
}