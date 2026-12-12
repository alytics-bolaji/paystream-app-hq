# variables.tf -- inputs for the managed database secret.
variable "region" {
  description = "AWS region to hold the secret in"
  type        = string
  default     = "eu-west-1"
}

variable "secret_name" {
  description = "Name of the secret in AWS Secrets Manager"
  type        = string
  default     = "paystream/db"
}

variable "db_user" {
  description = "Database user"
  type        = string
  default     = "paystream"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "paystream"
}

variable "db_password" {
  description = "The database password. Set it in terraform.tfvars (gitignored)."
  type        = string
  sensitive   = true
}
