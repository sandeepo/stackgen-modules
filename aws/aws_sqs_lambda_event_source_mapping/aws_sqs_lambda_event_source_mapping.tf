resource "aws_lambda_event_source_mapping" "this" {
  event_source_arn = var.event_source_arn
  function_name    = var.function_name
  batch_size       = var.batch_size
  enabled          = var.enabled

  dynamic "filter_criteria" {
    for_each = var.filter_pattern == "" || var.filter_pattern == null ? [] : [var.filter_pattern]
    content {
      filter {
        pattern = filter_criteria.value
      }
    }
  }

  scaling_config {
    maximum_concurrency = var.maximum_concurrency
  }
  tags = var.tags
}

resource "aws_lambda_permission" "this" {
  statement_id  = "SQSLambdaInvokeLambdaPermission"
  action        = "lambda:InvokeFunction"
  function_name = var.function_name
  principal     = "sqs.amazonaws.com"
  source_arn    = var.event_source_arn
}
 