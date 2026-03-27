resource "aws_elasticache_serverless_cache" "this" {
  engine = var.engine
  name   = var.name

  description          = var.description
  major_engine_version = var.major_engine_version
  kms_key_id           = var.kms_key_id

  cache_usage_limits {
    data_storage {
      maximum = var.data_storage_maximum != null ? var.data_storage_maximum : 10
      unit    = "GB"
    }

    ecpu_per_second {
      maximum = var.ecpus_maximum != null ? var.ecpus_maximum : 5000
    }
  }

  snapshot_retention_limit = var.snapshot_retention_limit
  daily_snapshot_time      = var.daily_snapshot_time

  subnet_ids = var.subnet_ids
  tags       = var.tags
}