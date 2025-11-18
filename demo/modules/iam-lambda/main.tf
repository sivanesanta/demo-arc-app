data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
  tags               = var.tags
}

# Basic Lambda execution policy
data "aws_iam_policy_document" "lambda_basic" {
  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }

  dynamic "statement" {
    for_each = var.enable_vpc ? [1] : []
    content {
      sid    = "VPCAccess"
      effect = "Allow"
      actions = [
        "ec2:CreateNetworkInterface",
        "ec2:DescribeNetworkInterfaces",
        "ec2:DeleteNetworkInterface",
        "ec2:AssignPrivateIpAddresses",
        "ec2:UnassignPrivateIpAddresses"
      ]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = var.enable_xray ? [1] : []
    content {
      sid    = "XRayAccess"
      effect = "Allow"
      actions = [
        "xray:PutTraceSegments",
        "xray:PutTelemetryRecords"
      ]
      resources = ["*"]
    }
  }
}

resource "aws_iam_policy" "lambda_basic" {
  name   = "${var.role_name}-basic-policy"
  policy = data.aws_iam_policy_document.lambda_basic.json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.lambda_basic.arn
}

# DynamoDB policy
data "aws_iam_policy_document" "dynamodb" {
  count = var.enable_dynamodb ? 1 : 0

  statement {
    sid     = "DynamoDBAccess"
    effect  = "Allow"
    actions = var.dynamodb_actions
    resources = concat(
      var.dynamodb_table_arns,
      [for arn in var.dynamodb_table_arns : "${arn}/index/*"]
    )
  }
}

resource "aws_iam_policy" "dynamodb" {
  count = var.enable_dynamodb ? 1 : 0

  name   = "${var.role_name}-dynamodb-policy"
  policy = data.aws_iam_policy_document.dynamodb[0].json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "dynamodb" {
  count = var.enable_dynamodb ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.dynamodb[0].arn
}

# ElastiCache policy (via Secrets Manager)
data "aws_iam_policy_document" "elasticache" {
  count = var.enable_elasticache ? 1 : 0

  statement {
    sid    = "ElastiCacheAccess"
    effect = "Allow"
    actions = [
      "elasticache:DescribeCacheClusters",
      "elasticache:DescribeReplicationGroups"
    ]
    resources = var.elasticache_arns
  }
}

resource "aws_iam_policy" "elasticache" {
  count = var.enable_elasticache ? 1 : 0

  name   = "${var.role_name}-elasticache-policy"
  policy = data.aws_iam_policy_document.elasticache[0].json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "elasticache" {
  count = var.enable_elasticache ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.elasticache[0].arn
}

# Secrets Manager policy
data "aws_iam_policy_document" "secrets_manager" {
  count = var.enable_secrets_manager ? 1 : 0

  statement {
    sid    = "SecretsManagerAccess"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = var.secrets_manager_arns
  }
}

resource "aws_iam_policy" "secrets_manager" {
  count = var.enable_secrets_manager ? 1 : 0

  name   = "${var.role_name}-secrets-policy"
  policy = data.aws_iam_policy_document.secrets_manager[0].json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "secrets_manager" {
  count = var.enable_secrets_manager ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.secrets_manager[0].arn
}

# S3 policy
data "aws_iam_policy_document" "s3" {
  count = var.enable_s3 ? 1 : 0

  statement {
    sid     = "S3Access"
    effect  = "Allow"
    actions = var.s3_actions
    resources = concat(
      var.s3_bucket_arns,
      [for arn in var.s3_bucket_arns : "${arn}/*"]
    )
  }
}

resource "aws_iam_policy" "s3" {
  count = var.enable_s3 ? 1 : 0

  name   = "${var.role_name}-s3-policy"
  policy = data.aws_iam_policy_document.s3[0].json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "s3" {
  count = var.enable_s3 ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.s3[0].arn
}

# Custom policies
resource "aws_iam_role_policy_attachment" "custom" {
  for_each = toset(var.custom_policy_arns)

  role       = aws_iam_role.lambda.name
  policy_arn = each.value
}
