# terraform/modules/compute/main.tf

# Lambda Layer for Dependencies
resource "aws_lambda_layer_version" "dependencies" {
  count               = var.create_lambda_layer ? 1 : 0
  layer_name          = "${var.project_name}-dependencies-${var.environment}"
  description         = "Python dependencies for Lambda functions"
  compatible_runtimes = ["python3.11"]
  s3_bucket           = var.lambda_deployment_bucket_id
  s3_key              = var.lambda_layer_s3_key

  lifecycle {
    create_before_destroy = true
  }
}

# Main Lambda Function (FastAPI)
resource "aws_lambda_function" "main" {
  function_name = "${var.project_name}-main-${var.environment}"
  description   = "Main FastAPI application for ARC"
  role          = var.lambda_execution_role_arn
  handler       = "lambda_handler.handler"
  runtime       = "python3.11"
  timeout       = 30
  memory_size   = 512

  s3_bucket = var.lambda_deployment_bucket_id
  s3_key    = var.lambda_function_s3_key

  layers = var.create_lambda_layer ? [aws_lambda_layer_version.dependencies[0].arn] : []

  environment {
    variables = merge({
      ENVIRONMENT             = var.environment
      OKTA_SECRET_ARN         = var.okta_secret_arn
      SNOWFLAKE_SECRET_ARN    = var.snowflake_secret_arn
      REDIS_ENDPOINT          = var.enable_elasticache ? aws_elasticache_replication_group.main[0].primary_endpoint_address : ""
      REDIS_PORT              = var.enable_elasticache ? aws_elasticache_replication_group.main[0].port : ""
      DATA_BUCKET             = var.lambda_data_bucket_id
      LOG_LEVEL               = var.log_level
      POWERTOOLS_SERVICE_NAME = var.project_name
    }, var.lambda_environment_variables)
  }

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [var.lambda_security_group_id]
  }

  tracing_config {
    mode = "Active"
  }

  reserved_concurrent_executions = var.lambda_reserved_concurrency

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-main-lambda-${var.environment}"
    }
  )

  lifecycle {
    ignore_changes = [
      s3_key,
      last_modified,
      qualified_arn,
      version
    ]
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_main
  ]
}

# Lambda Authorizer Function
resource "aws_lambda_function" "authorizer" {
  function_name = "${var.project_name}-authorizer-${var.environment}"
  description   = "JWT authorizer for API Gateway"
  role          = var.lambda_authorizer_role_arn
  handler       = "authorizer.handler"
  runtime       = "python3.11"
  timeout       = 10
  memory_size   = 256

  s3_bucket = var.lambda_deployment_bucket_id
  s3_key    = var.lambda_authorizer_s3_key

  environment {
    variables = {
      ENVIRONMENT     = var.environment
      OKTA_SECRET_ARN = var.okta_secret_arn
      LOG_LEVEL       = var.log_level
    }
  }

  tracing_config {
    mode = "Active"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-authorizer-lambda-${var.environment}"
    }
  )

  lifecycle {
    ignore_changes = [
      s3_key,
      last_modified,
      qualified_arn,
      version
    ]
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_authorizer
  ]
}

# Lambda Aliases for Blue-Green Deployment
resource "aws_lambda_alias" "main_live" {
  name             = "live"
  description      = "Live alias for main Lambda function"
  function_name    = aws_lambda_function.main.function_name
  function_version = aws_lambda_function.main.version

  lifecycle {
    ignore_changes = [function_version, routing_config]
  }
}

resource "aws_lambda_alias" "authorizer_live" {
  name             = "live"
  description      = "Live alias for authorizer Lambda function"
  function_name    = aws_lambda_function.authorizer.function_name
  function_version = aws_lambda_function.authorizer.version

  lifecycle {
    ignore_changes = [function_version]
  }
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "lambda_main" {
  name              = "/aws/lambda/${var.project_name}-main-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = var.common_tags
}

resource "aws_cloudwatch_log_group" "lambda_authorizer" {
  name              = "/aws/lambda/${var.project_name}-authorizer-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = var.common_tags
}

# ElastiCache Subnet Group
resource "aws_elasticache_subnet_group" "main" {
  count      = var.enable_elasticache ? 1 : 0
  name       = "${var.project_name}-elasticache-subnet-${var.environment}"
  subnet_ids = var.private_subnet_ids

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-elasticache-subnet-group-${var.environment}"
    }
  )
}

# ElastiCache Parameter Group
resource "aws_elasticache_parameter_group" "main" {
  count  = var.enable_elasticache ? 1 : 0
  name   = "${var.project_name}-redis-params-${var.environment}"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  parameter {
    name  = "timeout"
    value = "300"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-elasticache-params-${var.environment}"
    }
  )
}

# ElastiCache Replication Group (Multi-AZ Redis)
resource "aws_elasticache_replication_group" "main" {
  count                      = var.enable_elasticache ? 1 : 0
  replication_group_id       = "${var.project_name}-redis-${var.environment}"
  description                = "Redis cluster for ${var.project_name} ${var.environment}"
  engine                     = "redis"
  engine_version             = "7.0"
  node_type                  = var.elasticache_node_type
  num_cache_clusters         = var.elasticache_num_nodes
  parameter_group_name       = aws_elasticache_parameter_group.main[0].name
  port                       = 6379
  subnet_group_name          = aws_elasticache_subnet_group.main[0].name
  security_group_ids         = [var.elasticache_security_group_id]
  automatic_failover_enabled = var.elasticache_num_nodes > 1
  multi_az_enabled           = var.elasticache_num_nodes > 1
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  auth_token_enabled         = true
  auth_token                 = var.redis_auth_token
  apply_immediately          = false
  auto_minor_version_upgrade = true
  snapshot_retention_limit   = var.elasticache_snapshot_retention
  snapshot_window            = "03:00-05:00"
  maintenance_window         = "sun:05:00-sun:07:00"
  notification_topic_arn     = var.sns_topic_arn

  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.elasticache_slow_log[0].name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "slow-log"
  }

  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.elasticache_engine_log[0].name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "engine-log"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-redis-cluster-${var.environment}"
    }
  )
}

# ElastiCache CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "elasticache_slow_log" {
  count             = var.enable_elasticache ? 1 : 0
  name              = "/aws/elasticache/${var.project_name}-${var.environment}/slow-log"
  retention_in_days = var.log_retention_days

  tags = var.common_tags
}

resource "aws_cloudwatch_log_group" "elasticache_engine_log" {
  count             = var.enable_elasticache ? 1 : 0
  name              = "/aws/elasticache/${var.project_name}-${var.environment}/engine-log"
  retention_in_days = var.log_retention_days

  tags = var.common_tags
}

# Lambda CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.project_name}-lambda-errors-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "Lambda function error rate is too high"
  alarm_actions       = [var.sns_topic_arn]

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.common_tags
}

resource "aws_cloudwatch_metric_alarm" "lambda_duration" {
  alarm_name          = "${var.project_name}-lambda-duration-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Average"
  threshold           = "25000" # 25 seconds
  alarm_description   = "Lambda function duration is too high"
  alarm_actions       = [var.sns_topic_arn]

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.common_tags
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "${var.project_name}-lambda-throttles-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Sum"
  threshold           = "5"
  alarm_description   = "Lambda function is being throttled"
  alarm_actions       = [var.sns_topic_arn]

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.common_tags
}

# ElastiCache CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "elasticache_cpu" {
  count               = var.enable_elasticache ? 1 : 0
  alarm_name          = "${var.project_name}-elasticache-cpu-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = "300"
  statistic           = "Average"
  threshold           = "75"
  alarm_description   = "ElastiCache CPU utilization is too high"
  alarm_actions       = [var.sns_topic_arn]

  dimensions = {
    ReplicationGroupId = aws_elasticache_replication_group.main[0].id
  }

  tags = var.common_tags
}

resource "aws_cloudwatch_metric_alarm" "elasticache_memory" {
  count               = var.enable_elasticache ? 1 : 0
  alarm_name          = "${var.project_name}-elasticache-memory-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseMemoryUsagePercentage"
  namespace           = "AWS/ElastiCache"
  period              = "300"
  statistic           = "Average"
  threshold           = "90"
  alarm_description   = "ElastiCache memory utilization is too high"
  alarm_actions       = [var.sns_topic_arn]

  dimensions = {
    ReplicationGroupId = aws_elasticache_replication_group.main[0].id
  }

  tags = var.common_tags
}
