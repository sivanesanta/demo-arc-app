variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# variable "availability_zones" {
#   description = "List of availability zones"
#   type        = list(string)
#   default     = []
# }
variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "domain_name" {
  description = "Domain name for the application"
  type        = string
}


variable "api_stage" {
  type = string
}
# variable "vpc_cidr" {
#   description = "VPC CIDR block"
#   type        = string
# }

# variable "vpc_id" {
#   description = "VPC ID for Route 53 private hosted zone"
#   type        = string
# }

# variable "backend_api_domain" {
#   description = "Your existing backend API Gateway domain"
#   type        = string
# }

# variable "backend_api_stage" {
#   description = "Your existing backend API Gateway stage"
#   type        = string
#   default     = "prod"
# }

# variable "backend_api_key" {
#   description = "API key for backend API (if required)"
#   type        = string
#   default     = ""
#   sensitive   = true
# }

# variable "acm_certificate_arn" {
#   description = "ACM certificate ARN (must be in us-east-1 for CloudFront)"
#   type        = string
# }
