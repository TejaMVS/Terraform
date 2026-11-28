# Terraform

Terraform is an infrastructure provisioning tool and an Infrastructure as Code (IaC) tool. It allows you to define, provision, and manage infrastructure using configuration files.

## Terraform terminology

* **Provider:** A plugin that allows Terraform to communicate with a platform or service, such as AWS, Azure, or Google Cloud.
* **Resource:** An infrastructure component managed by Terraform, such as a virtual machine, network, or storage service.
* **Arguments:** Values supplied in a resource block to configure it. Example: `instance_type`, `ami`, and `name`.
* **Attributes:** Information exported by a resource after it has been created or read.

## Provider syntax

Providers are declared using a `provider` block. Provider arguments configure the connection to the target platform.

```terraform
provider "aws" {
  region = "us-east-1"
}
```

The provider name is between the quotes, and `region` is an argument that specifies where AWS resources will be created.

### AWS credentials

AWS credentials can be provided directly in the provider block:

```terraform
provider "aws" {
  region     = "us-east-1"
  access_key = "YOUR_ACCESS_KEY"
  secret_key = "YOUR_SECRET_KEY"
}
```

This method is not recommended because secrets can be stored in source code or Terraform state. Prefer environment variables or AWS IAM roles.

To use credentials as environment variables on Linux, macOS, or Git Bash:

```bash
export AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="YOUR_SECRET_KEY"
export AWS_DEFAULT_REGION="us-east-1"
```

For temporary AWS credentials, also export the session token:

```bash
export AWS_SESSION_TOKEN="YOUR_SESSION_TOKEN"
```

When using environment variables, the AWS provider block only needs the region:

```terraform
provider "aws" {
  region = "us-east-1"
}
```

On Windows PowerShell:

```powershell
$env:AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY"
$env:AWS_SECRET_ACCESS_KEY="YOUR_SECRET_KEY"
$env:AWS_DEFAULT_REGION="us-east-1"
$env:AWS_SESSION_TOKEN="YOUR_SESSION_TOKEN"
```

The variables are available only in the current terminal session. Terraform reads them automatically without storing credentials in the configuration. `AWS_SESSION_TOKEN` is required only with temporary credentials.

Terraform also supports Azure and Google Cloud providers:

```terraform
provider "azurerm" {
  features {}
}

provider "google" {
  project = "my-project-id"
  region  = "us-central1"
}
```

## Resource syntax

Resources are declared using a `resource` block:

```terraform
resource "<PROVIDER_RESOURCE_TYPE>" "<LOCAL_NAME>" {
  argument_name = argument_value
}
```

For example:

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  tags = {
    Name = "ExampleServer"
  }
}
```

In this example:

* `aws_instance` is the AWS provider resource type.
* `example` is the local name used to reference the resource in Terraform.
* `ami`, `instance_type`, and `tags` are arguments that configure the EC2 instance.

## Arguments and attributes

Arguments are values that you set when creating or configuring a resource:

```terraform
resource "aws_s3_bucket" "example" {
  bucket = "my-unique-example-bucket"
}
```

Attributes are values exposed by Terraform after a resource is created or read. They can be referenced by another resource or displayed as an output:

```terraform
resource "aws_subnet" "example" {
  vpc_id     = "vpc-0123456789abcdef0"
  cidr_block = "10.0.1.0/24"
}

resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.example.id
}

output "instance_id" {
  value = aws_instance.example.id
}
```

Here, `aws_subnet.example.id` is the `id` attribute of the subnet resource, and `aws_instance.example.id` is the ID attribute of the EC2 instance.

## Installing Terraform

Terraform can be installed on Windows and RHEL. The installation steps depend on the operating system and package manager. After installation, verify Terraform with:

```bash
terraform version
```

## Provider authentication

Terraform communicates with providers through provider-specific plugins and authentication mechanisms.

For AWS:

* Terraform uses the AWS provider to interact with AWS services.
* AWS Identity and Access Management (IAM) credentials authenticate Terraform requests.
* Credentials can be supplied using environment variables, an AWS CLI profile, IAM roles, or another supported AWS credential provider.

## Terraform workflow

```text
Terraform Configuration
        |
        v
Terraform Provider (AWS / Azure / GCP)
        |
        v
Authentication (IAM / Azure Identity / GCP IAM)
        |
        v
Cloud Resources
```


## Create an EC2 instance :
* Use the ec2 