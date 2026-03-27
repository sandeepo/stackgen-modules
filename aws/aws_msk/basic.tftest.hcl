#tftest.hcl
variables {
  region                                = "us-east-2"
  env                                   = "dev"
  msk_cluster_name                      = "test-msk-cluster"
  msk_kafka_version                     = "3.2.0"
  msk_number_of_broker_nodes            = "2"
  msk_broker_node_instance_type         = "kafka.m5.large"
  msk_broker_node_client_subnets        = ["subnet-123456787", "subnet-123456789"]
  msk_broker_node_security_group        = ["sg-1234567890"]
  vpc_id                                = "vpc-1234567890"
  msk_broker_node_volume_size           = 5
  msk_enable_provisioned_throughput     = false
  msk_volume_throughput                 = 0
  enable_jmx_exporter_in_broker         = false
  enable_node_exporter_in_broker        = false
  cloudwatch_retention_in_days          = 1
  enable_encryption_in_transit          = false
  encryption_client_broker              = "PLAINTEXT"
  encryption_in_cluster                 = false
  encryption_at_rest_use_custom_kms_key = false
  msk_configuration_kafka_version       = ["3.2.0"]
  msk_configuration_name                = "test-msk-cluster-conf"
  msk_configuration_server_properties   = "auto.create.topics.enable = true \n delete.topic.enable = true"
  manage_msk_serverless_cluster         = false
  aws_msk_vpc_connection_security_group = ["sg-1234567890"]
  aws_msk_vpc_connection_client_subnets = ["subnet-1234567", "subnet-1234567"]
  tags                                  = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_msk_cluster.this.cluster_name == "test-msk-cluster"
    error_message = "cluster name is not correct"
  }
}
