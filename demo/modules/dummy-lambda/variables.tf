# modules/lambda-service/variables.tf

variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "description" {
  description = "Description of the Lambda function"
  type        = string
  default     = ""
}

variable "handler" {
  description = "Lambda function handler"
  type        = string
  default     = "lambda_handler.handler"
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.11"
}

variable "timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 512
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrent executions for the function"
  type        = number
  default     = -1
}

variable "publish" {
  description = "Whether to publish creation/change as new Lambda Function Version"
  type        = bool
  default     = false
}

variable "execution_role_arn" {
  description = "ARN of the Lambda execution role"
  type        = string
}

variable "s3_bucket" {
  description = "S3 bucket containing the Lambda deployment package"
  type        = string
}

variable "s3_key" {
  description = "S3 key of the Lambda deployment package"
  type        = string
}

variable "s3_object_version" {
  description = "S3 object version of the Lambda deployment package"
  type        = string
  default     = null
}

variable "layer_arns" {
  description = "List of Lambda Layer ARNs to attach"
  type        = list(string)
  default     = []
}

variable "environment_variables" {
  description = "Map of environment variables"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "enable_vpc" {
  description = "Whether to enable VPC configuration"
  type        = bool
  default     = false
}

variable "subnet_ids" {
  description = "List of subnet IDs for VPC configuration"
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "List of security group IDs for VPC configuration"
  type        = list(string)
  default     = []
}

variable "enable_tracing" {
  description = "Whether to enable X-Ray tracing"
  type        = bool
  default     = true
}

variable "tracing_mode" {
  description = "X-Ray tracing mode (Active or PassThrough)"
  type        = string
  default     = "Active"
}

variable "dead_letter_arn" {
  description = "ARN of SQS queue or SNS topic for dead letter queue"
  type        = string
  default     = null
}

variable "ephemeral_storage_size" {
  description = "Size of the Lambda ephemeral storage (/tmp) in MB (512-10240)"
  type        = number
  default     = null
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention in days"
  type        = number
  default     = 7
}

variable "cloudwatch_kms_key_id" {
  description = "KMS key ID for CloudWatch Logs encryption"
  type        = string
  default     = null
}

variable "create_alias" {
  description = "Whether to create a Lambda alias"
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Name of the Lambda alias"
  type        = string
  default     = "live"
}

variable "alias_description" {
  description = "Description of the Lambda alias"
  type        = string
  default     = ""
}

variable "alias_function_version" {
  description = "Lambda function version for the alias (defaults to latest)"
  type        = string
  default     = null
}

variable "alias_routing_config" {
  description = "Map of additional version weights for alias routing"
  type        = map(number)
  default     = null
}

variable "create_api_gateway_permission" {
  description = "Whether to create API Gateway invoke permission"
  type        = bool
  default     = false
}

variable "api_gateway_execution_arn" {
  description = "Execution ARN of the API Gateway"
  type        = string
  default     = null
}

variable "create_eventbridge_permission" {
  description = "Whether to create EventBridge invoke permission"
  type        = bool
  default     = false
}

variable "eventbridge_rule_arn" {
  description = "ARN of the EventBridge rule"
  type        = string
  default     = null
}

variable "create_error_alarm" {
  description = "Whether to create error rate CloudWatch alarm"
  type        = bool
  default     = true
}

variable "error_threshold" {
  description = "Error count threshold for alarm"
  type        = number
  default     = 10
}

variable "error_alarm_evaluation_periods" {
  description = "Number of periods to evaluate for error alarm"
  type        = number
  default     = 2
}

variable "create_duration_alarm" {
  description = "Whether to create duration CloudWatch alarm"
  type        = bool
  default     = true
}

variable "duration_threshold" {
  description = "Duration threshold in milliseconds"
  type        = number
  default     = 25000
}

variable "duration_alarm_evaluation_periods" {
  description = "Number of periods to evaluate for duration alarm"
  type        = number
  default     = 2
}

variable "create_throttle_alarm" {
  description = "Whether to create throttle CloudWatch alarm"
  type        = bool
  default     = true
}

variable "throttle_threshold" {
  description = "Throttle count threshold"
  type        = number
  default     = 5
}

variable "throttle_alarm_evaluation_periods" {
  description = "Number of periods to evaluate for throttle alarm"
  type        = number
  default     = 1
}

variable "alarm_period" {
  description = "Period in seconds for CloudWatch alarms"
  type        = number
  default     = 300
}

variable "alarm_actions" {
  description = "List of ARNs for alarm actions (e.g., SNS topics)"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Map of tags to assign to resources"
  type        = map(string)
  default     = {}
}
