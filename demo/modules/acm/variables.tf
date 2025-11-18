variable "domain_name" {
  type = string
}
variable "san" {
  type    = list(string)
  default = []
}

variable "route53_zone_id" {
  type = string
}

# Should be "us-east-1" for CloudFront, else "regional"
variable "provider" {
  type    = string
  default = "regional"
}

variable "tags" {
  type    = map(string)
  default = {}
}
