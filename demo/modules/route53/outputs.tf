output "zone_id" {
  description = "Route 53 zone ID"
  value       = aws_route53_zone.private.zone_id
}

output "zone_name" {
  description = "Route 53 zone name"
  value       = aws_route53_zone.private.name
}

output "name_servers" {
  description = "Route 53 name servers"
  value       = aws_route53_zone.private.name_servers
}
