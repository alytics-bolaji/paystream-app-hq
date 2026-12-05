# variables.tf -- inputs for the prod environment.
variable "region" {
  description = "AWS region for prod"
  type        = string
  default     = "eu-west-1"
}

variable "instance_type" {
  description = "EC2 size for prod"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair, for SSH access"
  type        = string
}

variable "my_ip" {
  description = "Your public IP in CIDR form (e.g. 1.2.3.4/32) allowed to SSH in"
  type        = string
}
