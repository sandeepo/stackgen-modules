#tftest.hcl
variables {
  env                                      = "dev"
  region                                   = "us-east-1"
  aws_mq_broker_name                       = "test-mq-broker"
  aws_mq_broker_engine_type                = "ActiveMQ"
  aws_mq_broker_engine_version             = "5.17.6"
  aws_mq_broker_host_instance_type         = "mq.t2.micro"
  aws_mq_broker_username                   = "testUser"
  aws_mq_broker_password                   = "MindTheGapMakeSomeCRAP"
  enable_console_access_to_user            = false
  user_groups                              = null
  aws_mq_broker_apply_immediately          = false
  aws_mq_broker_authentication_strategy    = "simple"
  aws_mq_broker_auto_minor_version_upgrade = false
  aws_mq_broker_deployment_mode            = "SINGLE_INSTANCE"
  encryption_at_rest_use_custom_kms_key    = true
  day_of_week_for_maintenance_window       = "MONDAY"
  time_of_day_for_maintenance_window       = "02:00"
  time_zone_for_maintenance_window         = "CET"
  aws_mq_broker_publicly_accessible        = false
  security_groups                          = null
  subnet_ids                               = null
  aws_mq_broker_storage_type               = "efs"
  ldap_hosts                               = null
  ldap_role_base                           = null
  ldap_role_name                           = null
  ldap_role_search_matching                = null
  ldap_role_search_subtree                 = null
  ldap_service_account_password            = null
  ldap_service_account_username            = null
  ldap_user_base                           = null
  ldap_user_role_name                      = null
  ldap_user_search_matching                = null
  ldap_user_search_subtree                 = null
  enable_general_log                       = false
  enable_audit_log                         = false
  tags                                     = {}
  aws_mq_configuration_data                = <<DATA
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<broker xmlns="http://activemq.apache.org/schema/core">
  <plugins>
    <forcePersistencyModeBrokerPlugin persistenceFlag="true"/>
    <statisticsBrokerPlugin/>
    <timeStampingBrokerPlugin ttlCeiling="86400000" zeroExpirationOverride="86400000"/>
  </plugins>
</broker>
DATA
}

run "validate" {

  command = plan
  assert {
    condition     = aws_mq_broker.this.broker_name == "test-mq-broker"
    error_message = "MQ broker name is not correct"
  }
  assert {
    condition     = aws_mq_configuration.this.name == "test-mq-broker-config"
    error_message = "MQ broker config name is not correct"
  }

}