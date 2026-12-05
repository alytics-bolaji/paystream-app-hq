# bootstrap — create the remote-state backend (run once)

This creates the S3 bucket that holds Terraform state. It uses **local state**
(there is no backend block) because it is the thing that builds the backend — it
cannot store its own state in a bucket that does not exist yet.

Locking needs no separate service. Since Terraform 1.10 the S3 backend locks the
state itself (`use_lockfile = true`, set in each environment's `backend.tf`): it
writes a small `<key>.tflock` object next to the state in this same bucket, so
only one `apply` can hold the state at a time. The old DynamoDB lock table is no
longer required — you will still see `dynamodb_table` in pre-1.10 code.

```bash
cp terraform.tfvars.example terraform.tfvars   # set a globally-unique bucket name
terraform init
terraform apply                                 # creates the bucket (4 resources)
terraform output                                # note the bucket name
```

Run this **once for the whole team**. Then put the bucket name into each
environment's `backend.tf`. You normally never destroy this, it holds the state
for every environment.
