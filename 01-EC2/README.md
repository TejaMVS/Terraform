# 1-EC2: Provision a Single AWS EC2 Instance

This Terraform example creates one EC2 instance in AWS. It demonstrates the basic relationship between a Terraform provider, an AWS resource, and the Terraform workflow.

## Architecture Flow

```text
Terraform CLI
     |
     | terraform init
     v
Downloads the AWS provider
     |
     | terraform plan / apply
     v
AWS Provider (hashicorp/aws)
     |
     | Uses AWS credentials and ap-southeast-2 region
     v
AWS API
     |
     v
Creates EC2 instance "test"
     |
     v
Name tag: HelloWorld
```

## File Overview

| File | Purpose |
|---|---|
| `provider.tf` | Defines the required Terraform and AWS provider versions and configures AWS region `ap-southeast-2`. |
| `ec2.tf` | Declares the `aws_instance.test` resource with an AMI and instance type. |
| `.terraform.lock.hcl` | Locks the AWS provider dependency to version `6.74.0` for reproducible installations. |

## AWS Resources Created

The configuration creates the following resource:

- **Resource:** `aws_instance.test`
- **AMI:** `ami-0705fe1e9a50e0d57`
- **Instance type:** `t3.micro`
- **Region:** `ap-southeast-2` (Sydney)
- **Name tag:** `HelloWorld`

> **Note:** The AMI must exist in `ap-southeast-2` and be compatible with the selected instance type. The AMI value is region-specific.

## How It Works

1. Terraform reads all `.tf` files in this directory.
2. `provider.tf` tells Terraform to use the AWS provider and operate in `ap-southeast-2`.
3. `ec2.tf` declares the desired EC2 instance configuration.
4. `terraform init` downloads provider plugins and reads the dependency lock file.
5. `terraform plan` compares the desired configuration with the current AWS state.
6. `terraform apply` sends the required API calls to AWS and creates the EC2 instance.
7. Terraform stores resource information in the local Terraform state file for future changes and destruction.

## Prerequisites

- Terraform `>= 1.10.0`
- An AWS account
- AWS credentials configured through one of the supported AWS credential methods, such as:
  - AWS CLI profile
  - Environment variables
  - IAM role
- Permission to create EC2 instances
- An existing AMI ID in the configured region

AWS credentials should not be added directly to the Terraform files.

## Usage

Run these commands from this folder:

```bash
cd 1-EC2

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Confirm the apply when prompted. To apply without an interactive confirmation:

```bash
terraform apply -auto-approve
```

## Verify the Instance

After applying successfully:

1. Open the AWS Management Console.
2. Select region **ap-southeast-2** (Sydney).
3. Open **EC2 > Instances**.
4. Find the instance tagged:

```text
Name = HelloWorld
```

You can also verify it with the AWS CLI:

```bash
aws ec2 describe-instances \
  --region ap-southeast-2 \
  --filters "Name=tag:Name,Values=HelloWorld" "Name=instance-state-name,Values=pending,running"
```

## Clean Up

Delete the EC2 instance and remove resources managed by this configuration:

```bash
terraform destroy
```

Review the destroy plan and confirm when prompted.

## Important Notes

- This example creates a **public AWS resource** and may incur EC2 usage charges.
- No variables, security group, key pair, subnet, or user data configuration is included.
- AWS may use the default VPC and default networking settings for the instance.
- The instance configuration does not specify SSH access or enable a public IP explicitly.
- `terraform.tfstate` and local state-related files should not be committed if they may contain sensitive values; this repository's `.gitignore` controls ignored files.
- The AMI is hard-coded and must be verified before reuse in a different account or region.
