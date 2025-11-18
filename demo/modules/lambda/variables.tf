variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "handler" {
  description = "Lambda handler"
  type        = string
  default     = "main.handler"
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.11"
}

variable "timeout" {
  description = "Function timeout in seconds"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Memory size in MB"
  type        = number
  default     = 512
}

variable "role_arn" {
  description = "IAM role ARN for Lambda"
  type        = string
}

variable "create_package" {
  description = "Whether to create package from source_dir"
  type        = bool
  default     = true
}

variable "source_dir" {
  description = "Source directory for Lambda code"
  type        = string
  default     = ""
}

variable "package_path" {
  description = "Path to pre-built package"
  type        = string
  default     = ""
}

variable "lambda_layers" {
  description = "List of Lambda layer ARNs"
  type        = list(string)
  default     = []
}

# variable "subnet_ids" {
#   description = "Subnet IDs for VPC configuration"
#   type        = list(string)
# }

# variable "security_group_ids" {
#   description = "Security group IDs for VPC configuration"
#   type        = list(string)
# }

variable "environment_variables" {
  description = "Environment variables for Lambda"
  type        = map(string)
  default     = {}
}

variable "enable_xray" {
  description = "Enable X-Ray tracing"
  type        = bool
  default     = true
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrent executions"
  type        = number
  default     = -1
}

variable "provisioned_concurrency" {
  description = "Provisioned concurrency count"
  type        = number
  default     = 0
}

# variable "dead_letter_arn" {
#   description = "ARN for dead letter queue/topic"
#   type        = string
#   default     = ""
# }

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

# variable "allow_api_gateway" {
#   description = "Allow API Gateway to invoke this function"
#   type        = bool
#   default     = false
# }

# variable "api_gateway_execution_arn" {
#   description = "API Gateway execution ARN"
#   type        = string
#   default     = ""
# }

variable "create_alias" {
  description = "Create Lambda alias"
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Alias name"
  type        = string
  default     = "live"
}

variable "alias_function_version" {
  description = "Function version for alias"
  type        = string
  default     = "$LATEST"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
