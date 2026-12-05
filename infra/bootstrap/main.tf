# main.tf -- the remote-state backend: just an S3 bucket for the state files.
#
# Locking no longer needs a separate service. Since Terraform 1.10 the S3
# backend locks the state itself: with use_lockfile = true (set in each
# environment's backend.tf) Terraform writes a small <key>.tflock object next to
# the state in THIS bucket, using S3's conditional writes so only one apply can
# hold it at a time. So all we create here is the bucket.
#
# (The older way was a separate DynamoDB table; you will still see
# dynamodb_table in pre-1.10 code. It is no longer required.)

provider "aws" {
  region = var.region
}

# The bucket that will hold every environment's state file (and its lock file).
resource "aws_s3_bucket" "state" {
  bucket = var.state_bucket
  tags = {
    Name    = "paystream-tfstate"
    Project = "paystream"
  }
}

# Keep every past version of the state, so a bad apply can be rolled back.
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt the state at rest (it can contain secrets).
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# State is private. Block every form of public access to this bucket.
resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
