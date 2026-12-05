# variables.tf -- inputs for the state backend.
variable "region" {
  description = "AWS region to create the state bucket in"
  type        = string
  default     = "eu-west-1"
}

variable "state_bucket" {
  description = "A GLOBALLY-UNIQUE S3 bucket name to hold Terraform state"
  type        = string
}
