output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.vpc.private_subnet_id
}

output "bastion_public_ip" {
  description = "Public IP of the bastion host — use this to SSH in"
  value       = module.ec2.bastion_public_ip
}

output "bastion_private_ip" {
  description = "Private IP of the bastion host"
  value       = module.ec2.bastion_private_ip
}

output "app_private_ip" {
  description = "Private IP of the app server — SSH via bastion"
  value       = module.ec2.app_private_ip
}

output "ssh_bastion_command" {
  description = "SSH command to connect to the bastion host"
  value       = "ssh -i ~/.ssh/${var.key_pair_name}.pem ec2-user@${module.ec2.bastion_public_ip}"
}

output "ssh_app_via_bastion" {
  description = "SSH command to connect to the app server via bastion"
  value       = "ssh -i ~/.ssh/${var.key_pair_name}.pem -J ec2-user@${module.ec2.bastion_public_ip} ubuntu@${module.ec2.app_private_ip}"
}
