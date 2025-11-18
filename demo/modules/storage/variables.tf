variable "project_name" {
  type        = string
  description = "The name of the project"
}

variable "environment" {
  type        = string
  description = "The deployment environment (e.g., dev, staging, prod)"
}

variable "common_tags" {
  type        = map(string)
  default     = {}
  description = "Common tags to apply to all resources"
}

variable "allowed_origins" {
  type        = list(string)
  description = "List of allowed origins for CORS configuration"
  default     = ["*"]
}


# variable "lambda_execution_role_arn" {
#   type        = list(string)
#   description = "The ARN of the Lambda execution role"
# }
