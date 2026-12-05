# outputs.tf -- values this module hands back to the environment that called it.
output "instance_public_ip" {
  description = "Public IP of this environment's Paystream instance"
  value       = aws_instance.paystream.public_ip
}

output "vpc_id" {
  description = "The id of this environment's VPC"
  value       = aws_vpc.this.id
}

output "ssh_command" {
  description = "Ready-made SSH command for this environment's instance"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.paystream.public_ip}"
}
