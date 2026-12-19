# Terraform Loops, Data Sources, and Functions

## Loops

Loops create or configure multiple resources from a collection.

| Method | Purpose |
|---|---|
| `count` | Create multiple resources using an index |
| `for_each` | Create resources for items in a set or map |
| `dynamic` | Generate repeated nested configuration blocks |

### Count

```terraform
resource "aws_instance" "example" {
  count         = 2
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"

  tags = {
    Name = "Server-${count.index}"
  }
}
```

### For Each

```terraform
variable "instances" {
  type    = set(string)
  default = ["api", "worker"]
}

resource "aws_instance" "example" {
  for_each      = var.instances
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"

  tags = {
    Name = each.key
  }
}
```

### Dynamic Block

Dynamic blocks generate repeated nested blocks.

```terraform
variable "ingress_rules" {
  type = list(object({
    port        = number
    protocol    = string
    cidr_blocks = list(string)
  }))

  default = [
    {
      port        = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      port        = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

resource "aws_security_group" "example" {
  name = "example-security-group"

  dynamic "ingress" {
    for_each = var.ingress_rules

    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

## Data Sources

Data sources read existing information without creating or managing the resource.

```terraform
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
}
```

## Built-in Functions

Terraform functions perform data transformation and calculations.

### Lookup

`lookup(map, key, default)` returns the value for a key or a default value when the key does not exist.

**Syntax**

```terraform
lookup(map, key, default)
```

```terraform
variable "instance_types" {
  type = map(string)

  default = {
    dev  = "t3.micro"
    prod = "t3.medium"
  }
}

resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = lookup(var.instance_types, "dev", "t3.micro")
}
```

### Merge

`merge()` combines multiple maps. Values in later maps override earlier values.

**Syntax**

```terraform
merge(map1, map2, ...)
```

```terraform
locals {
  common_tags = {
    Project = "Training"
    Owner   = "DevOps"
  }

  environment_tags = {
    Environment = "Development"
  }

  resource_tags = merge(local.common_tags, local.environment_tags)
}
```

### Length

`length()` returns the number of items in a collection or the number of characters in a string.

**Syntax**

```terraform
length(value)
```

```terraform
variable "instances" {
  type    = list(string)
  default = ["api", "worker", "database"]
}

locals {
  instance_count = length(var.instances)
}
```

### Matchkeys

`matchkeys(values, keys, searchset)` returns values whose corresponding keys match an item in `searchset`.

**Syntax**

```terraform
matchkeys(values, keys, searchset)
```

```terraform
locals {
  names = ["api", "worker", "database"]
  ids   = ["i-111", "i-222", "i-333"]

  matched_ids = matchkeys(local.ids, local.names, ["api", "database"])
}
```

The result is `["i-111", "i-333"]`.


## Terraform State

Terraform stores resource metadata and configuration state in `terraform.tfstate`.

The state file:

- Tracks the resources managed by Terraform
- Maps Terraform resource names to real infrastructure IDs
- Stores resource attributes used in expressions
- Is locked while Terraform is performing an action
- Must be managed remotely when multiple team members work on the same configuration

### Remote State

AWS S3 can store and lock Terraform state files.

To secure the remote state file:

- Restrict delete permissions for users
- Enable versioning on the S3 bucket
- Enable replication or maintain a backup bucket
- Use encryption and appropriate bucket policies
- Enable state locking so only one Terraform operation modifies the state at a time

Previously, DynamoDB was used for state locking. Many AWS configurations can now use S3 native state locking.

Example backend configuration:

```terraform
terraform {
  backend "s3" {
    bucket       = "my-terraform-state"
    key          = "production/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Never edit the state file manually.

## Locals

Locals store reusable expressions and calculated values.

- Local values are not separate input variables
- Local values cannot be overwritten
- Locals can use functions and expressions
- Locals can combine values from one or more variables

```terraform
variable "project" {
  type    = string
  default = "training"
}

variable "environment" {
  type    = string
  default = "development"
}

locals {
  name_prefix = "${var.project}-${var.environment}"
  common_tags = {
    Project     = var.project
    Environment = var.environment
  }
}

resource "aws_s3_bucket" "example" {
  bucket = "${local.name_prefix}-bucket"
  tags   = local.common_tags
}
```

