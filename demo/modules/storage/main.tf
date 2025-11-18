# terraform/modules/storage/main.tf

# # S3 Bucket for Lambda Data
# resource "aws_s3_bucket" "lambda_data" {
#   bucket = "${var.project_name}-lambda-data-${var.environment}"

#   tags = merge(
#     var.common_tags,
#     {
#       Name        = "${var.project_name}-lambda-data-bucket-${var.environment}"
#       Purpose     = "Lambda application data"
#       Environment = var.environment
#     }
#   )
# }

# resource "aws_s3_bucket_versioning" "lambda_data" {
#   bucket = aws_s3_bucket.lambda_data.id

#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket_server_side_encryption_configuration" "lambda_data" {
#   bucket = aws_s3_bucket.lambda_data.id

#   rule {
#     apply_server_side_encryption_by_default {
#       sse_algorithm = "AES256"
#     }
#   }
# }

# resource "aws_s3_bucket_public_access_block" "lambda_data" {
#   bucket = aws_s3_bucket.lambda_data.id

#   block_public_acls       = true
#   block_public_policy     = true
#   ignore_public_acls      = true
#   restrict_public_buckets = true
# }

# resource "aws_s3_bucket_lifecycle_configuration" "lambda_data" {
#   bucket = aws_s3_bucket.lambda_data.id

#   rule {
#     id     = "transition-old-data"
#     status = "Enabled"

#     transition {
#       days          = 90
#       storage_class = "STANDARD_IA"
#     }

#     transition {
#       days          = 180
#       storage_class = "GLACIER_IR"
#     }

#     noncurrent_version_transition {
#       noncurrent_days = 30
#       storage_class   = "STANDARD_IA"
#     }

#     noncurrent_version_expiration {
#       noncurrent_days = 90
#     }
#   }

#   rule {
#     id     = "clean-incomplete-uploads"
#     status = "Enabled"

#     abort_incomplete_multipart_upload {
#       days_after_initiation = 7
#     }
#   }
# }

# # S3 Bucket Policy for Lambda Access Only
# resource "aws_s3_bucket_policy" "lambda_data" {
#   bucket = aws_s3_bucket.lambda_data.id

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Sid    = "AllowLambdaAccess"
#         Effect = "Allow"
#         Principal = {
#           AWS = var.lambda_execution_role_arn
#         }
#         Action = [
#           "s3:GetObject",
#           "s3:PutObject",
#           "s3:DeleteObject"
#         ]
#         Resource = "${aws_s3_bucket.lambda_data.arn}/*"
#       },
#       {
#         Sid    = "AllowLambdaListBucket"
#         Effect = "Allow"
#         Principal = {
#           AWS = var.lambda_execution_role_arn
#         }
#         Action   = "s3:ListBucket"
#         Resource = aws_s3_bucket.lambda_data.arn
#       },
#       {
#         Sid       = "DenyInsecureTransport"
#         Effect    = "Deny"
#         Principal = "*"
#         Action    = "s3:*"
#         Resource = [
#           aws_s3_bucket.lambda_data.arn,
#           "${aws_s3_bucket.lambda_data.arn}/*"
#         ]
#         Condition = {
#           Bool = {
#             "aws:SecureTransport" = "false"
#           }
#         }
#       }
#     ]
#   })
# }

# S3 Bucket for CloudTrail Logs
resource "aws_s3_bucket" "cloudtrail_logs" {
  bucket = "${var.project_name}-cloudtrail-logs-${var.environment}"

  tags = merge(
    var.common_tags,
    {
      Name        = "${var.project_name}-cloudtrail-logs-${var.environment}"
      Purpose     = "CloudTrail audit logs"
      Environment = var.environment
    }
  )
}

resource "aws_s3_bucket_versioning" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    id     = "archive-old-logs"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}

# CloudTrail bucket policy
resource "aws_s3_bucket_policy" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.cloudtrail_logs.arn
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.cloudtrail_logs.arn}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# S3 Bucket for Lambda Deployment Packages
resource "aws_s3_bucket" "lambda_deployment" {
  bucket = "${var.project_name}-lambda-deployment-${var.environment}"

  tags = merge(
    var.common_tags,
    {
      Name        = "${var.project_name}-lambda-deployment-${var.environment}"
      Purpose     = "Lambda deployment packages"
      Environment = var.environment
    }
  )
}

resource "aws_s3_bucket_versioning" "lambda_deployment" {
  bucket = aws_s3_bucket.lambda_deployment.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "lambda_deployment" {
  bucket = aws_s3_bucket.lambda_deployment.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "lambda_deployment" {
  bucket = aws_s3_bucket.lambda_deployment.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "lambda_deployment" {
  bucket = aws_s3_bucket.lambda_deployment.id

  rule {
    id     = "keep-recent-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}
