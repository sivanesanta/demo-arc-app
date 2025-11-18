variable "secret_name" {
  description = "The name of the secret"
  type        = string
}

variable "secret_description" {
  description = "A description of the secret"
  type        = string
  default     = "My secret"
}

# variable "secret_tags" {
#   description = "Tags to associate with the secret"
#   type        = map(string)
#   default     = {}
# }

variable "secret_string" {
  description = "A plain-text string to store as the secret value"
  type        = string
  default     = ""
}

variable "secret_value" {
  description = "The value of the secret (if secret_string is not used)"
  type        = string
  default     = ""
}
