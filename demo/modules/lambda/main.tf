# demo/modules/lambda/main.tf

data "archive_file" "lambda" {
  count = var.create_package ? 1 : 0

  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/builds/${var.function_name}.zip"
}

resource "aws_lambda_function" "main" {
  filename         = var.create_package ? data.archive_file.lambda[0].output_path : var.package_path
  function_name    = var.function_name
  role             = var.role_arn
  handler          = var.handler
  runtime          = var.runtime
  timeout          = var.timeout
  memory_size      = var.memory_size
  source_code_hash = var.create_package ? data.archive_file.lambda[0].output_base64sha256 : filebase64sha256(var.package_path)

  layers = var.lambda_layers

  # vpc_config {
  #   subnet_ids         = var.subnet_ids
  #   security_group_ids = var.security_group_ids
  # }

  environment {
    variables = var.environment_variables
  }

  tracing_config {
    mode = var.enable_xray ? "Active" : "PassThrough"
  }

  reserved_concurrent_executions = var.reserved_concurrent_executions

  # dynamic "dead_letter_config" {
  #   for_each = var.dead_letter_arn != "" ? [1] : []
  #   content {
  #     target_arn = var.dead_letter_arn
  #   }
  # }

  tags = merge(
    var.tags,
    {
      Name = var.function_name
    }
  )
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# resource "aws_lambda_permission" "api_gateway" {
#   count = var.allow_api_gateway ? 1 : 0

#   statement_id  = "AllowAPIGatewayInvoke"
#   action        = "lambda:InvokeFunction"
#   function_name = aws_lambda_function.main.function_name
#   principal     = "apigateway.amazonaws.com"
#   source_arn    = "${var.api_gateway_execution_arn}/*/*"
# }

resource "aws_lambda_alias" "main" {
  count = var.create_alias ? 1 : 0

  name             = var.alias_name
  description      = "Alias for ${var.function_name}"
  function_name    = aws_lambda_function.main.arn
  function_version = var.alias_function_version
}

resource "aws_lambda_provisioned_concurrency_config" "main" {
  count = var.provisioned_concurrency > 0 ? 1 : 0

  function_name                     = aws_lambda_function.main.function_name
  provisioned_concurrent_executions = var.provisioned_concurrency
  qualifier                         = var.create_alias ? aws_lambda_alias.main[0].name : aws_lambda_function.main.version
}
