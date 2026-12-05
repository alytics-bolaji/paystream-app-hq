# infra/ — Paystream infrastructure, grown up (Week 17)

Week 15 wrote the Kenya estate as a single flat config in `terraform/`, with its
state in a file on your laptop. That is fine for one person and one environment.
This folder is the production-grade version of the same idea:

- **One reusable module** (`modules/paystream-estate`) defines the estate once.
- **Three environments** (`environments/dev`, `staging`, `prod`) each call that
  module with their own inputs — same shape, different sizes and networks.
- **Shared remote state** lives in an S3 bucket, and the S3 backend locks it
  itself (use_lockfile) so two people can never write the state at the same time.

## Layout

```
infra/
  bootstrap/                 create the S3 state bucket (run ONCE)
  modules/
    paystream-estate/        the reusable estate: VPC, subnet, firewall, EC2
  environments/
    dev/                     calls the module; state key env/dev/terraform.tfstate
    staging/                 calls the module; state key env/staging/terraform.tfstate
    prod/                    calls the module; state key env/prod/terraform.tfstate
```

## Order of operations

1. `cd bootstrap` → create the state bucket and lock table (uses LOCAL state,
   because the remote backend does not exist yet). Do this once for the whole team.
2. Put the bucket name into each environment's `backend.tf`.
3. In each environment: `terraform init` (connects to the shared state), then
   `plan` / `apply` as usual.

See each sub-folder's README for details, and the Week 17 lab guide for the
full walkthrough.
