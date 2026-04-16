# Remote state stored in S3 with DynamoDB locking.
# Create these resources manually ONCE before running terraform init:
#
#   aws s3api create-bucket --bucket <your-bucket-name> --region us-east-1
#   aws s3api put-bucket-versioning --bucket <your-bucket-name> \
#       --versioning-configuration Status=Enabled
#   aws dynamodb create-table --table-name terraform-lock \
#       --attribute-definitions AttributeName=LockID,AttributeType=S \
#       --key-schema AttributeName=LockID,KeyType=HASH \
#       --billing-mode PAY_PER_REQUEST
#
# Then replace the bucket name below with your actual bucket name.

terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"   # CHANGE THIS
    key            = "project1-vpc-bastion/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
  }
}
