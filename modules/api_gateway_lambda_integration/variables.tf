
# E.g. from aws_api_gateway_rest_api.gigs_rest_api.id
variable "rest_api_id" {
  description = "ID of rest api"
  type        = string
}

# E.g. from aws_api_gateway_rest_api.gigs_rest_api.execution_arn
variable "rest_api_execution_arn" {
  description = "Execution ARN of the rest api"
  type        = string
}

# E.g. from aws_api_gateway_resource.healthcheck_root.id
variable "gateway_resource_id" {
  description = "The ID of the api gateway resource e.g. api/healthcheck"
  type        = string
}

# http_method
variable "http_method" {
  description = "The HTTP Method to use e.g. GET or POST"
  type        = string
}

# E.g. from module.health_check_lambda.invoke_arn
variable "lambda_invoke_arn" {
  description = "The invocation ARN of the target lambda"
  type        = string
}

# E.g. from module.health_check_lambda.function_name
variable "lambda_function_name" {
  description = "The name of the target lambda"
  type        = string
}
