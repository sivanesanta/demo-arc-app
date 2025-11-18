variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
}

variable "api_description" {
  description = "Description of the API Gateway"
  type        = string
  default     = ""
}

variable "api_type" {
  description = "API Gateway type: REGIONAL (public) or PRIVATE (VPC only)"
  type        = string
  default     = "REGIONAL"
  validation {
    condition     = contains(["REGIONAL", "PRIVATE"], var.api_type)
    error_message = "api_type must be either REGIONAL or PRIVATE"
  }
}

variable "stage_name" {
  description = "Stage name for deployment"
  type        = string
  default     = "dev"
}

variable "routes" {
  description = "Map of routes with their Lambda integrations"
  type = map(object({
    lambda_invoke_arn = string
  }))
}

variable "enable_authorizer" {
  description = "Enable Lambda authorizer"
  type        = bool
  default     = false
}

variable "authorizer_lambda_invoke_arn" {
  description = "Invoke ARN of the authorizer Lambda"
  type        = string
  default     = ""
}

variable "authorizer_role_arn" {
  description = "IAM role ARN for the authorizer"
  type        = string
  default     = ""
}

variable "authorizer_ttl" {
  description = "TTL for authorizer cache in seconds"
  type        = number
  default     = 300
}

variable "api_key_required" {
  description = "Whether API key is required"
  type        = bool
  default     = false
}

variable "vpc_endpoint_ids" {
  description = "VPC endpoint IDs for private API (required if api_type = PRIVATE)"
  type        = list(string)
  default     = []
}

variable "enable_xray" {
  description = "Enable X-Ray tracing"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "logging_level" {
  description = "Logging level (OFF, ERROR, INFO)"
  type        = string
  default     = "INFO"
}

variable "enable_data_trace" {
  description = "Enable data trace logging"
  type        = bool
  default     = false
}

variable "throttling_burst_limit" {
  description = "Throttling burst limit"
  type        = number
  default     = 5000
}

variable "throttling_rate_limit" {
  description = "Throttling rate limit"
  type        = number
  default     = 10000
}

variable "create_usage_plan" {
  description = "Create usage plan with API keys"
  type        = bool
  default     = false
}

variable "quota_limit" {
  description = "Quota limit for usage plan"
  type        = number
  default     = 1000000
}

variable "quota_period" {
  description = "Quota period (DAY, WEEK, MONTH)"
  type        = string
  default     = "MONTH"
}

variable "api_keys" {
  description = "Map of API key names"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
