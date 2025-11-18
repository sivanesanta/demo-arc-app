output "api_id" {
  description = "ID of the API Gateway"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_arn" {
  description = "ARN of the API Gateway"
  value       = aws_api_gateway_rest_api.main.arn
}

output "api_endpoint" {
  description = "Endpoint URL of the API"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "stage_arn" {
  description = "ARN of the stage"
  value       = aws_api_gateway_stage.main.arn
}

output "execution_arn" {
  description = "Execution ARN of the API Gateway"
  value       = aws_api_gateway_rest_api.main.execution_arn
}

output "api_keys" {
  description = "API keys created"
  value       = { for k, v in aws_api_gateway_api_key.main : k => v.value }
  sensitive   = true
}
