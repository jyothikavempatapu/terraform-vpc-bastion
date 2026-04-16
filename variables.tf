variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for tagging and naming resources"
  type        = string
  default     = "vpc-bastion"
}

variable "environment" {
  description = "Deployment environment (dev or prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be either 'dev' or 'prod'."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "172.16.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet (bastion host)"
  type        = string
  default     = "172.16.8.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet (app server)"
  type        = string
  default     = "172.16.10.0/24"
}

variable "availability_zone" {
  description = "Availability zone for subnets"
  type        = string
  default     = "us-east-1a"
}

variable "bastion_instance_type" {
  description = "EC2 instance type for the bastion host"
  type        = string
  default     = "t2.micro"
}

variable "app_instance_type" {
  description = "EC2 instance type for the private app server"
  type        = string
  default     = "t2.micro"
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string
  # No default — must be provided by the user
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the bastion host"
  type        = string
  default     = "0.0.0.0/0"   # Restrict this to your IP in production: e.g. "203.0.113.5/32"
}

variable "bastion_ami" {
  description = "AMI ID for the bastion host (Amazon Linux 2023)"
  type        = string
  default     = "ami-07d9b9ddc6cd8dd30"   # Amazon Linux 2023, us-east-1 — update per region
}

variable "app_ami" {
  description = "AMI ID for the private app server (Ubuntu 24.04)"
  type        = string
  default     = "ami-0c7217cdde317cfec"   # Ubuntu 24.04 LTS, us-east-1 — update per region
}
