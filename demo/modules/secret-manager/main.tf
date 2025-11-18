
resource "aws_secretsmanager_secret" "some_secret" {
  name        = var.secret_name
  description = var.secret_description
  # tags        = var.secret_tags
  #policy = jsonencode({
  #  Version = "2012-10-17"
  #  Statement = [
  #    {
  #      Effect    = "Allow"
  #      Principal = "*"
  #      Action    = "secretsmanager:GetSecretValue"
  #      Resource  = "*"
  #    }
  #  ]
  #})
}

resource "aws_secretsmanager_secret_version" "secret_version" {
  secret_id     = aws_secretsmanager_secret.some_secret.id
  secret_string = var.secret_string
}