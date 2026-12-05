# variables.tf -- inputs for the dev environment.
variable "region" {
  description = "AWS region for dev"
  type        = string
  default     = "eu-west-1"
}

variable "instance_type" {
  description = "EC2 size for dev"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair, for SSH access"
  type        = string
}

variable "my_ip" {
  description = "Your public IP in CIDR form (e.g. 1.2.3.4/32) allowed to SSH in"
  type        = string
}
