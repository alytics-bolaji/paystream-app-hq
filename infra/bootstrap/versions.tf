# versions.tf -- Terraform and provider versions for the bootstrap.
terraform {
  required_version = ">= 1.10" # S3-native state locking (use_lockfile) needs 1.10+
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # NOTE: no backend block here on purpose. The bootstrap uses LOCAL state,
  # because it is the thing that CREATES the remote state bucket -- it cannot
  # store its state in a bucket that does not exist yet (chicken and egg).
}
