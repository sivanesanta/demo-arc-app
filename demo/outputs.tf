# output "s3_bucket_name" {
#   description = "S3 Bucket Name for Frontend"
#   value       = module.s3_frontend.bucket_name
# }

# output "cloudfront_distribution_id" {
#   description = "CloudFront Distribution ID"
#   value       = module.cloudfront.distribution_id
# }

# output "cloudfront_domain_name" {
#   description = "CloudFront Domain Name"
#   value       = module.cloudfront.distribution_domain_name
# }

# output "waf_web_acl_id" {
#   description = "WAF Web ACL ID"
#   value       = module.waf.web_acl_id
# }

# output "route53_zone_id" {
#   description = "Route 53 Private Hosted Zone ID"
#   value       = module.route53.zone_id
# }

# output "website_url" {
#   description = "Website URL"
#   value       = "https://${var.domain_name}"
# }

output "function_name" {
  description = "Name of the Lambda function"
  value       = module.test_lambda.function_name
}

output "function_arn" {
  description = "ARN of the Lambda function"
  value       = module.test_lambda.function_arn
}
