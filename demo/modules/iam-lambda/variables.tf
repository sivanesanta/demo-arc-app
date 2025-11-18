variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "enable_vpc" {
  description = "Enable VPC permissions"
  type        = bool
  default     = true
}

variable "enable_xray" {
  description = "Enable X-Ray permissions"
  type        = bool
  default     = true
}

variable "enable_dynamodb" {
  description = "Enable DynamoDB permissions"
  type        = bool
  default     = false
}

variable "dynamodb_table_arns" {
  description = "List of DynamoDB table ARNs"
  type        = list(string)
  default     = []
}

variable "dynamodb_actions" {
  description = "List of DynamoDB actions to allow"
  type        = list(string)
  default = [
    "dynamodb:GetItem",
    "dynamodb:PutItem",
    "dynamodb:UpdateItem",
    "dynamodb:DeleteItem",
    "dynamodb:Query",
    "dynamodb:Scan",
    "dynamodb:BatchGetItem",
    "dynamodb:BatchWriteItem"
  ]
}

variable "enable_elasticache" {
  description = "Enable ElastiCache permissions"
  type        = bool
  default     = false
}

variable "elasticache_arns" {
  description = "List of ElastiCache cluster ARNs"
  type        = list(string)
  default     = []
}

variable "enable_secrets_manager" {
  description = "Enable Secrets Manager permissions"
  type        = bool
  default     = false
}

variable "secrets_manager_arns" {
  description = "List of Secrets Manager ARNs"
  type        = list(string)
  default     = []
}

variable "enable_s3" {
  description = "Enable S3 permissions"
  type        = bool
  default     = false
}

variable "s3_bucket_arns" {
  description = "List of S3 bucket ARNs"
  type        = list(string)
  default     = []
}

variable "s3_actions" {
  description = "List of S3 actions to allow"
  type        = list(string)
  default = [
    "s3:GetObject",
    "s3:PutObject",
    "s3:DeleteObject",
    "s3:ListBucket"
  ]
}

variable "custom_policy_arns" {
  description = "List of custom policy ARNs to attach"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
