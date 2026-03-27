variables {
  region = "us-west-2"
  name   = "serverless"
  engine = "redis"

  description              = "description"
  major_engine_version     = "7"
  kms_key_id               = null
  data_storage_maximum     = null
  ecpus_maximum            = null
  snapshot_retention_limit = 10
  daily_snapshot_time      = "09:00"

  subnet_ids = []
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }
}

run "test" {
  command = plan
  assert {
    condition     = aws_elasticache_serverless_cache.this.name == "serverless"
    error_message = "The test for aws_elasticache_serverless did not pass."
  }
}