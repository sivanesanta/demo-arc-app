variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment"
  type        = string
}

variable "domain_name" {
  description = "Domain name"
  type        = string
}

variable "s3_bucket_domain" {
  description = "S3 bucket regional domain name"
  type        = string
}

variable "s3_bucket_id" {
  description = "S3 bucket ID"
  type        = string
}

variable "backend_api_domain" {
  description = "Backend API domain"
  type        = string
}

variable "backend_api_stage" {
  description = "Backend API stage"
  type        = string
}

variable "backend_api_key" {
  description = "Backend API key"
  type        = string
  sensitive   = true
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN"
  type        = string
}

variable "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  type        = string
}

variable "tags" {
  description = "Tags to be attached for the resource"
  type        = map(string)
  default = {
  }
}
