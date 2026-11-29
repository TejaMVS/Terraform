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


## Terrraform state :
* terraform.tfstate
* terraform.tfstate.backup
* state file is locked , while the terraform action is happening 
* We have to manage state file remotely while multiple members are working 
* State file should be locked when someone is working on it 

* s3 - we use s3 to store files and lock it 
* previously we need to used dynamo db and lock it . Now s3 came up with lock feature 

* Secure the state file :
  * users should not have access to delete the state file 
  * The statefile should have versions 
  * backup bucket with replication

## Locals :
* locals are varaibales with extra capabilities :
* you cant add two variables in the variables file . Locals helps to add the two variables 
* local values cant be overwritten 
* we can store functions or expression in local   