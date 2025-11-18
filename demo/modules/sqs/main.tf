
resource "aws_sqs_queue" "queue" {
  name                       = var.queue_name
  visibility_timeout_seconds = var.visibility_timeout_seconds
  kms_master_key_id          = var.aws_kms_key_arn
  redrive_policy             = var.redrive_policy
  lifecycle {
    ignore_changes = [visibility_timeout_seconds]
  }
}
