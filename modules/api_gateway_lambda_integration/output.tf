# needed for the API Gateway Deployment to rebuild when integrations change

output "method_id" {
  description = "ID of the api gateway method"
  value       = aws_api_gateway_method.integration_method.id
}

output "integration_id" {
  description = "ID of the api gateway integration"
  value       = aws_api_gateway_integration.lambda_integration.id
}
