resource "aws_apigatewayv2_integration" "this" {
  api_id = var.apigateway_id

  integration_uri    = var.lambda_invoke_arn
  integration_type   = "AWS_PROXY"
  integration_method = "POST"
}

# route all requests to the Lambda function
resource "aws_apigatewayv2_route" "api_gw" {
  api_id = var.apigateway_id

  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.this.id}"
}



