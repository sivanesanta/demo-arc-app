# terraform/modules/monitoring/variables.tf

variable "project_name" {
  type        = string
  description = "The name of the project"
}
variable "environment" {
  type        = string
  description = "The deployment environment (e.g., dev, staging, prod)"
}
variable "aws_region" {
  type        = string
  description = "The AWS region to deploy resources in"
}
variable "aws_account_id" {
  type        = string
  description = "The AWS account ID"
}
variable "cloudtrail_bucket_id" {
  type        = string
  description = "The ID of the CloudTrail S3 bucket"
}
variable "s3_bucket_arns" {
  type        = list(string)
  description = "List of ARNs for S3 buckets to monitor"
}
variable "alert_emails" {
  type        = list(string)
  description = "List of email addresses to send alerts to"
}
variable "api_log_group_name" {
  type        = string
  description = "The name of the API Gateway log group"
}
variable "api_gateway_name" {
  type        = string
  description = "The name of the API Gateway"
}
variable "common_tags" {
  type        = map(string)
  default     = {}
  description = "Common tags to apply to all resources"
}
