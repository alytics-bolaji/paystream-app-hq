# module: paystream-estate

The Paystream estate (VPC, public subnet, internet gateway, route table,
security group, EC2) as one reusable module. An environment calls it like this:

```hcl
module "estate" {
  source        = "../../modules/paystream-estate"
  env           = "dev"
  vpc_cidr      = "10.10.0.0/16"
  subnet_cidr   = "10.10.1.0/24"
  instance_type = "t3.micro"
  key_name      = var.key_name
  my_ip         = var.my_ip
}
```

**Inputs:** `env`, `vpc_cidr`, `subnet_cidr`, `instance_type` (default
`t3.micro`), `key_name`, `my_ip`.
**Outputs:** `instance_public_ip`, `vpc_id`, `ssh_command`.

The module declares no provider — it inherits the AWS provider (and region)
from the environment that calls it.
