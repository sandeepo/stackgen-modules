variables {
  table_name                     = "example_table"
  env                            = "dev"
  region                         = "us-west-2"
  stream_view_type               = "NEW_AND_OLD_IMAGES"
  point_in_time_recovery_enabled = false
  server_side_encryption_enabled = false
}

run "validate" {

  command = plan
  assert {
    condition     = aws_dynamodb_table.this.name == "example_table"
    error_message = "DynamoDB table name is not correct"
  }

}
