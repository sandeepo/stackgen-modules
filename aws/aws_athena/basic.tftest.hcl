variables {
  query_name        = "test-athena-query"
  query_description = "test-athena-query"
  query             = "SELECT * FROM \"testdb\".\"testtable\" limit 10;"

  workgroup_name                   = "appcd-athena-test"
  workgroup_description            = "appcd-athena-test-description"
  workgroup_state                  = "ENABLED"
  workgroup_force_destroy          = true
  result_output_location           = "s3://appcd-aws-athena-db/output/"
  database_name                    = "testdb"
  bucket_name                      = "appcd-aws-athena-db"
  set_acl_configuration            = false
  require_encryption_configuration = false
  expected_bucket_owner            = null
  database_force_destroy           = true
  kms_key                          = null
  tags                             = {}

  region = "us-east-1"
  env    = "test"

}

run "validate" {
  command = plan

  assert {
    condition     = aws_athena_named_query.this.name == "test-athena-query"
    error_message = "AWS Athena query name is not correct"
  }
}