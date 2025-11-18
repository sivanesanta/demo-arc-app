
variable "queue_name" {
  description = "The name of the SQS queue"
  type        = string
}
variable "aws_kms_key_arn" {
  description = "The ARN of the KMS key to use for encryption"
  type        = string
}

variable "visibility_timeout_seconds" {
  description = "The visibility timeout for the SQS queue"
  type        = number
}

variable "redrive_policy" {
  description = "The redrive policy for the SQS queue"
  type        = string
  default     = null
}