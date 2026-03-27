variables {
  region                    = "us-east-2"
  env                       = "dev"
  name                      = "test-kinesis-stream"
  shard_count               = "1"
  retention_period          = 24
  shard_level_metrics       = null
  enforce_consumer_deletion = true
  encryption_type           = "KMS"
  stream_mode               = "PROVISIONED"
  stream_consumer_name      = "test-kinesis-stream-consumer"
  tags                      = {}
}

run "validate" {

  command = plan
  assert {
    condition     = aws_kinesis_stream.this.name == "test-kinesis-stream"
    error_message = "Kinesis stream name is not correct"
  }

}
