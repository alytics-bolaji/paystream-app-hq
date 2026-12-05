# outputs.tf -- pass the module's outputs straight back out, so "terraform
# output" in this folder shows this environment's instance.
output "instance_public_ip" {
  description = "Public IP of the staging instance"
  value       = module.estate.instance_public_ip
}

output "vpc_id" {
  description = "The id of the staging VPC"
  value       = module.estate.vpc_id
}

output "ssh_command" {
  description = "Ready-made SSH command for the staging instance"
  value       = module.estate.ssh_command
}
