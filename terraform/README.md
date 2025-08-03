# Terraform

## Files

| File | Purpose |
|------|---------|
| `provider.tf` | Terraform and AWS provider configuration |
| `vpc.tf` | VPC, subnets, internet gateway |
| `route_tables.tf` | Public route table and associations |
| `sg.tf` | Security group (SSH from `allowed_ssh_cidr`, HTTP from anywhere) |
| `ec2.tf` | EC2 instance with IMDSv2 and encrypted root volume |
| `iam.tf` | IAM role and instance profile (SSM + CloudWatch) |
| `rsa_private_key.tf` | TLS key pair and local private key file |
| `output.tf` | Outputs and Ansible inventory generation |
| `variable.tf` | Input variables and validation |
| `terraform.tfvars` | Non-secret variable values |

## State security

Terraform state contains sensitive data (private keys, resource attributes).
The state file is **not committed** to Git (see `.gitignore`).

For a shared or team environment, use a remote backend:

```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "depi-final-project/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```
