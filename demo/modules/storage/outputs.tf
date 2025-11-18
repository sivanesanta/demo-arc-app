
# output "lambda_data_bucket_id" {
#   value = aws_s3_bucket.lambda_data.id
# }

output "cloudtrail_logs_bucket_id" {
  value = aws_s3_bucket.cloudtrail_logs.id
}

output "lambda_deployment_bucket_id" {
  value = aws_s3_bucket.lambda_deployment.id
}
output "lambda_deployment_bucket_arn" {
  value = aws_s3_bucket.lambda_deployment.arn
}

# output "lambda_data_bucket_arn" {
#   value = aws_s3_bucket.lambda_data.arn
# }

output "cloudtrail_logs_bucket_arn" {
  value = aws_s3_bucket.cloudtrail_logs.arn
}

