variables {
  cluster_id                = "example-cluster"
  engine                    = "redis"
  node_type                 = "cache.m5.large"
  num_cache_nodes           = 1
  family                    = "redis7"
  port                      = null
  use_vpc                   = false
  enable_redis_log_delivery = false
  subnet_ids                = null
  security_group_ids        = null
  env                       = "dev"
  az_mode                   = "single-az"
  region                    = "us-east-1"
  tags                      = {}
  user_id                   = "test-user_id"
  user_name                 = "test"
  access_string             = "localhost"
  password                  = "test123pswdtestrt"
}

run "validate" {

  command = plan
  assert {
    condition     = aws_elasticache_cluster.this.cluster_id == "example-cluster"
    error_message = "AWS ElastiCache cluster name is not correct"
  }

}