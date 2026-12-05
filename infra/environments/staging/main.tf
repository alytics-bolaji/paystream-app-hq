# main.tf -- the staging environment. It is deliberately thin: it sets the provider
# and calls the shared estate module with this environment's own values. The
# CIDRs are unique to staging so the three VPCs never overlap.

provider "aws" {
  region = var.region
}

module "estate" {
  source        = "../../modules/paystream-estate"
  env           = "staging"
  vpc_cidr      = "10.20.0.0/16"
  subnet_cidr   = "10.20.1.0/24"
  instance_type = var.instance_type
  key_name      = var.key_name
  my_ip         = var.my_ip
}
