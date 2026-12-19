# Terraform

Terraform is an Infrastructure as Code (IaC) tool that provisions and manages infrastructure using declarative configuration files.

## Core Terminology

| Term | Description |
|---|---|
| **Provider** | Plugin used to communicate with a platform, such as AWS, Azure, or Google Cloud |
| **Resource** | Infrastructure component managed by Terraform, such as an EC2 instance or security group |
| **Argument** | Configuration value supplied inside a block |
| **Attribute** | Value exposed by a resource after it is created or read |

## Provider Configuration

A provider block configures the target platform and region.

```terraform
provider "aws" {
  region = "us-east-1"
}
```

Provider-specific documentation:

- [AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)

## AWS Authentication

Use an AWS credentials file, environment variables, or an IAM role whenever possible. Avoid placing access keys directly in Terraform configuration files.

### Using AWS CLI

```powershell
aws configure
aws s3 ls
```

AWS CLI credentials are stored under the current user's `.aws` directory.

### Using Environment Variables

For Linux, macOS, or Git Bash:

```bash
export AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="YOUR_SECRET_KEY"
export AWS_DEFAULT_REGION="us-east-1"
```

For temporary credentials, also set:

```bash
export AWS_SESSION_TOKEN="YOUR_SESSION_TOKEN"
```

For Windows PowerShell:

```powershell
$env:AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY"
$env:AWS_SECRET_ACCESS_KEY="YOUR_SECRET_KEY"
$env:AWS_DEFAULT_REGION="us-east-1"
$env:AWS_SESSION_TOKEN="YOUR_SESSION_TOKEN"
```

Environment variables apply only to the current terminal session. Terraform automatically reads them.

## Resource Syntax

```terraform
resource "<PROVIDER_RESOURCE_TYPE>" "<LOCAL_NAME>" {
  argument_name = argument_value
}
```

Example EC2 instance:

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"

  tags = {
    Name = "ExampleServer"
  }
}
```

- `aws_instance` is the AWS resource type.
- `example` is the local name used in Terraform expressions.
- `ami`, `instance_type`, and `tags` are arguments.

## Arguments and Attributes

Arguments configure a resource:

```terraform
resource "aws_s3_bucket" "example" {
  bucket = "my-unique-example-bucket"
}
```

Attributes expose values generated after a resource is created:

```terraform
resource "aws_subnet" "example" {
  vpc_id     = "vpc-0123456789abcdef0"
  cidr_block = "10.0.1.0/24"
}

resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.example.id
}

output "instance_id" {
  value = aws_instance.example.id
}
```

Here, `aws_subnet.example.id` and `aws_instance.example.id` are resource attributes.

## Local Setup

### Install Terraform

```powershell
winget install -e --id Hashicorp.Terraform
terraform version
```

### Install AWS CLI

```powershell
winget install -e --id Amazon.AWSCLI
aws --version
```

## Terraform Workflow

```text
Terraform Configuration
          |
          v
Terraform Provider
          |
          v
Cloud Authentication
          |
          v
Cloud Infrastructure
```

## Practice Exercises

- Create an EC2 instance using Terraform.
- Create a security group using Terraform.
- Review AWS resource documentation before configuring resources:
  - [AWS EC2 Instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance)
  - [AWS Security Group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group)
