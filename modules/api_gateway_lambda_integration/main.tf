resource "aws_api_gateway_method" "integration_method" {
  rest_api_id   = var.rest_api_id
  resource_id   = var.gateway_resource_id
  http_method   = var.http_method # e.g. "GET" or "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "lambda_integration" {
  rest_api_id             = var.rest_api_id
  resource_id             = var.gateway_resource_id
  http_method             = aws_api_gateway_method.integration_method.http_method # from above
  type                    = "AWS_PROXY"
  integration_http_method = "POST"                # from api gw into lambda
  uri                     = var.lambda_invoke_arn # the lambda to call
}

resource "aws_lambda_permission" "apigw_lambda_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${var.rest_api_execution_arn}/*/*/*"
}
