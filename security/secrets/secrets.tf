# secrets.tf -- the Paystream database credentials, in AWS Secrets Manager
# instead of in git. This is the ONE place the real password lives; the cluster
# pulls it from here with External Secrets (see ../external-secrets/).

provider "aws" {
  region = var.region
}

# The secret container (its name/ARN; the value is the version below).
resource "aws_secretsmanager_secret" "db" {
  name        = var.secret_name
  description = "Paystream database credentials, managed, never committed to git"
  tags = {
    Project = "paystream"
  }
}

# The current value, stored as JSON so it can hold several keys at once.
resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    POSTGRES_PASSWORD = var.db_password
    DATABASE_URL      = "postgres://${var.db_user}:${var.db_password}@paystream-postgres:5432/${var.db_name}"
  })
}
