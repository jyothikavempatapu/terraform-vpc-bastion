# Project 1 — VPC + Bastion Host with Terraform

Provisions a secure two-subnet AWS VPC with a bastion host (public subnet) and a private app server (private subnet) using Terraform modules.

## Architecture

```
Internet
    │
    ▼
Internet Gateway
    │
    ▼
┌─────────────────────────────────────────────┐
│              VPC (172.16.0.0/16)            │
│                                             │
│  ┌─────────────────────┐                   │
│  │   Public Subnet      │                   │
│  │   172.16.8.0/24      │                   │
│  │                      │                   │
│  │  ┌───────────────┐   │                   │
│  │  │  Bastion Host │   │                   │
│  │  │  (Amazon Lin) │   │                   │
│  │  │  Public IP ✓  │   │                   │
│  │  └───────┬───────┘   │                   │
│  └──────────┼───────────┘                   │
│             │ SSH only                      │
│  ┌──────────┼───────────┐                   │
│  │   Private Subnet      │                   │
│  │   172.16.10.0/24      │                   │
│  │                       │                   │
│  │  ┌────────────────┐   │                   │
│  │  │   App Server   │   │                   │
│  │  │   (Ubuntu)     │   │                   │
│  │  │  No public IP  │   │                   │
│  │  └────────────────┘   │                   │
│  └───────────────────────┘                   │
└─────────────────────────────────────────────┘
```

**Security design:**
- Bastion: SSH open to `allowed_ssh_cidr` (restrict to your IP in prod)
- App server: SSH only from bastion security group — no direct internet access
- Private subnet has no route to internet gateway

## Prerequisites

1. Terraform >= 1.5.0
2. AWS CLI configured (`aws configure`)
3. An existing EC2 Key Pair in your target region
4. An S3 bucket + DynamoDB table for Terraform state (see backend.tf)

## Quick Start

### Step 1 — Set up Terraform state backend (once only)
```bash
# Create S3 bucket
aws s3api create-bucket --bucket my-terraform-state-bucket --region us-east-1
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB lock table
aws dynamodb create-table \
  --table-name terraform-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

### Step 2 — Update backend.tf
Edit `backend.tf` and replace `your-terraform-state-bucket` with your actual bucket name.

### Step 3 — Initialize Terraform
```bash
cd project1-vpc-bastion
terraform init
```

### Step 4 — Plan
```bash
terraform plan \
  -var="key_pair_name=my-key-pair" \
  -var="environment=dev" \
  -var="allowed_ssh_cidr=YOUR.IP.HERE/32"
```

### Step 5 — Apply
```bash
terraform apply \
  -var="key_pair_name=my-key-pair" \
  -var="environment=dev" \
  -var="allowed_ssh_cidr=YOUR.IP.HERE/32"
```

### Step 6 — SSH in
After apply, Terraform outputs the exact SSH commands:
```bash
# Connect to bastion
ssh -i ~/.ssh/my-key-pair.pem ec2-user@<bastion_public_ip>

# Connect to app server via bastion (ProxyJump)
ssh -i ~/.ssh/my-key-pair.pem \
  -J ec2-user@<bastion_public_ip> \
  ubuntu@<app_private_ip>
```

### Step 7 — Destroy
```bash
terraform destroy \
  -var="key_pair_name=my-key-pair" \
  -var="environment=dev"
```

## Customization

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | `us-east-1` | AWS region |
| `vpc_cidr` | `172.16.0.0/16` | VPC CIDR block |
| `public_subnet_cidr` | `172.16.8.0/24` | Public subnet CIDR |
| `private_subnet_cidr` | `172.16.10.0/24` | Private subnet CIDR |
| `bastion_instance_type` | `t2.micro` | Bastion EC2 type |
| `app_instance_type` | `t2.micro` | App server EC2 type |
| `allowed_ssh_cidr` | `0.0.0.0/0` | **Restrict this to your IP** |

## Module Structure

```
modules/
├── vpc/             # VPC, subnets, IGW, route tables
├── security-groups/ # Bastion + app security groups
└── ec2/             # Bastion + app EC2 instances
```
