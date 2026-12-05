# variables.tf -- the inputs this module accepts. The caller (an environment)
# passes a value for each, which is how one module builds dev, staging and prod.
variable "env" {
  description = "Environment name: dev, staging or prod (used in names and tags)"
  type        = string
}

variable "vpc_cidr" {
  description = "IP range for this environment's VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "IP range for the public subnet inside the VPC"
  type        = string
}

variable "instance_type" {
  description = "EC2 size for this environment"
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
