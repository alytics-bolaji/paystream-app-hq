# backend.tf -- where this environment's state lives: the SHARED S3 bucket, with
# a key unique to staging. The S3 backend locks the state itself via
# use_lockfile: Terraform writes a small <key>.tflock object next to the state
# in the same bucket, so two applies can never collide. No DynamoDB needed.
#
# A backend block cannot use variables, so paste your real bucket name here
# (from the bootstrap output) in place of the placeholder below.
terraform {
  backend "s3" {
    bucket       = "paystream-tfstate-CHANGE-ME-01" # <-- your bootstrap bucket
    key          = "env/staging/terraform.tfstate"     # unique per environment
    region       = "eu-west-1"
    use_lockfile = true                              # S3-native state locking (TF 1.10+)
    encrypt      = true
  }
}
