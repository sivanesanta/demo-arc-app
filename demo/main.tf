#demo/main.tf 

# terraform {
#   backend "s3" {
#     bucket         = "arc-test-terraform-state"
#     key            = "demo/terraform.tfstate"
#     region         = "ap-southeast-1"
#     dynamodb_table = "arc-test-terraform-locks"
#     encrypt        = true
#     kms_key_id     = "arn:aws:kms:ap-southeast-1:957830945368:key/1bcb47c7-de28-4a0f-9df5-16cd29540b6e"
#   }
# }

locals {
  project_name = var.project_name
  common_tags = {
    Project     = "ARC-Application"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

data "aws_caller_identity" "current" {}

# backend
module "service_iam" {
  source = "./modules/iam-lambda"

  role_name              = "${var.project_name}-${var.environment}-service-role"
  enable_vpc             = false
  enable_xray            = false
  enable_dynamodb        = false
  enable_elasticache     = false
  enable_secrets_manager = false

}

module "test_lambda" {
  source = "./modules/lambda"

  function_name = "${var.project_name}-${var.environment}-user-service"
  handler       = "main.handler"
  runtime       = "python3.11"
  timeout       = 30
  memory_size   = 512
  role_arn      = module.service_iam.role_arn

  # Path to your user service code
  create_package = true
  source_dir     = "${path.root}/api/user-service"

  # subnet_ids         = data.aws_subnets.private.ids
  # security_group_ids = [aws_security_group.lambda.id]

  # environment_variables = {
  #   ENVIRONMENT    = var.environment
  #   USERS_TABLE    = module.users_table.table_name
  #   REDIS_ENDPOINT = module.redis.primary_endpoint_address
  #   REDIS_PORT     = tostring(module.redis.port)
  #   LOG_LEVEL      = "INFO"
  # }

  # allow_api_gateway         = false
  # api_gateway_execution_arn = module.api_gateway.execution_arn
  enable_xray        = false
  log_retention_days = 7
}



module "s3_backend" {
  source       = "./modules/s3"
  bucket_name  = "backend-storage"
  project_name = var.project_name
  environment  = var.environment
}

module "api_gateway" {
  source = "./modules/api"

  api_name        = "${var.project_name}-${var.environment}-api"
  api_description = "Private Backend API for ${var.project_name}"
  api_type        = "PRIVATE" # IMPORTANT: Private API accessible only via VPC endpoint
  stage_name      = var.environment

  # Define routes - each route maps to a Lambda function
  routes = {
    "users" = {
      lambda_invoke_arn = module.user_service_lambda.invoke_arn
    }
    "products" = {
      lambda_invoke_arn = module.product_service_lambda.invoke_arn
    }
  }

  # VPC Endpoint IDs - API Gateway only accepts requests from these endpoints
  vpc_endpoint_ids = [
    module.vpc_endpoints.endpoint_ids["execute-api"]
  ]

  # Enable JWT authorization for all routes
  enable_authorizer            = true
  authorizer_lambda_invoke_arn = module.authorizer_lambda.invoke_arn
  authorizer_role_arn          = aws_iam_role.api_gateway_authorizer.arn
  authorizer_ttl               = 300

  # Enable API key requirement and usage plans
  api_key_required       = true
  create_usage_plan      = true
  quota_limit            = 1000000
  quota_period           = "MONTH"
  throttling_burst_limit = 5000
  throttling_rate_limit  = 10000

  # Create API keys for different clients
  api_keys = {
    "cloudfront" = "CloudFront Distribution Key"
  }

  enable_xray        = true
  logging_level      = "INFO"
  log_retention_days = 7
}

module "s3_cloudtrail" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
  bucket_name  = "cloudtrail-logs"
}

resource "aws_s3_bucket_policy" "cloudtrail_logs" {
  bucket = module.s3_cloudtrail.bucket_id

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
        Resource = module.s3_cloudtrail.bucket_arn
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${module.s3_cloudtrail.bucket_arn}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}




# S3 Module for Frontend Static Assets
module "s3_frontend" {
  source       = "./modules/s3"
  bucket_name  = "frontend"
  project_name = var.project_name
  environment  = var.environment
}

resource "aws_s3_bucket_policy" "frontend" {
  bucket = module.s3_frontend.bucket_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = module.cloudfront.distribution_arn
          }
        }
      }
    ]
  })
}


# WAF Module
module "waf" {
  source = "./modules/waf"

  project_name = var.project_name
  environment  = var.environment
}

data "aws_route53_zone" "public" {
  name         = var.domain_name
  private_zone = false
}

module "acm" {
  source          = "./modules/acm"
  domain_name     = var.domain_name
  route53_zone_id = data.aws_route53_zone.public.zone_id
  provider        = "us-east-1"
}

module "cloudfront" {
  source       = "./modules/cloudfront"
  project_name = var.project_name
  environment  = var.environment

  domain_name         = var.domain_name
  acm_certificate_arn = module.acm.certificate_arn
  s3_bucket_domain    = module.s3_frontend.bucket_regional_domain_name
  s3_bucket_id        = module.s3_frontend.bucket_id
  backend_api_domain  = module.api_gateway.api_endpoint
  backend_api_stage   = var.api_stage
  backend_api_key     = module.api_gateway.api_keys["cloudfront"]
  waf_web_acl_arn     = module.waf.web_acl_arn
}


resource "aws_s3_bucket_policy" "frontend" {
  bucket = module.s3_frontend.bucket_id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${module.s3_frontend.bucket_arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = module.cloudfront.distribution_arn
          }
        }
      }
    ]
  })
}

# # Route53 Module
module "route53" {
  source = "./modules/route53"

  project_name              = var.project_name
  environment               = var.environment
  domain_name               = var.domain_name
  cloudfront_domain_name    = module.cloudfront.distribution_domain_name
  cloudfront_hosted_zone_id = module.cloudfront.distribution_hosted_zone_id
}

