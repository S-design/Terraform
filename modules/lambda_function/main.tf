resource "aws_iam_role" "lambda_role" {
  name = "${var.academy_sub_domain}-${var.name}-lambda-role"
  tags = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Fetch an AWS Managed Policy ARN (best practice)
data "aws_iam_policy" "aws_lambda_basic_execution" {
  arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = data.aws_iam_policy.aws_lambda_basic_execution.arn
}

resource "aws_lambda_function" "lambda_function" {
  function_name    = "${var.academy_sub_domain}-${var.name}-lambda"
  runtime          = var.node_version
  handler          = var.handler
  role             = aws_iam_role.lambda_role.arn
  filename         = var.package_path
  source_code_hash = filebase64sha256(var.package_path)
  timeout          = var.timeout // seconds
  tags             = var.tags
  environment {
    variables = var.env_vars
  }
}
