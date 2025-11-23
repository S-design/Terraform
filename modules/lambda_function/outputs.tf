output "function_name" {
  description = "Name of the lambda function"
  value       = aws_lambda_function.lambda_function.function_name
}

output "function_arn" {
  description = "ARN of the lambda function"
  value       = aws_lambda_function.lambda_function.arn
}

output "invoke_arn" {
  description = "Invocation ARN of the lambda"
  value       = aws_lambda_function.lambda_function.invoke_arn
}

output "role_name" {
  description = "Name of the custom lambda role"
  value       = aws_iam_role.lambda_role.name
}

output "role_arn" {
  description = "ARN of the custom lambda role"
  value       = aws_iam_role.lambda_role.arn
}
