# Terraform Variables and Loops

## Input Variables

Input variables make Terraform configurations reusable and configurable.

```terraform
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

Reference the variable in a resource:

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = var.instance_type
}
```

## Variable Definition Methods

Terraform supports multiple ways to assign variable values:

1. `default` value in `variables.tf`
2. `terraform.tfvars` or `*.auto.tfvars`
3. Command-line `-var` or `-var-file`
4. Environment variables using `TF_VAR_<variable_name>`

Example:

```powershell
terraform apply -var="instance_type=t3.small"
terraform apply -var-file="production.tfvars"
```

PowerShell environment variable:

```powershell
$env:TF_VAR_instance_type="t3.small"
```

## Variable Precedence

If the same variable is assigned in multiple places, Terraform uses the highest-priority value:

1. Command-line `-var` and `-var-file`
2. `*.auto.tfvars` and `*.auto.tfvars.json`
3. `terraform.tfvars` and `terraform.tfvars.json`
4. `TF_VAR_<name>` environment variables
5. Variable `default` value

Reference: [Terraform variable definition precedence](https://developer.hashicorp.com/terraform/language/values/variables#variable-definition-precedence)

## Conditional Expressions

Use a conditional expression to select a value based on a condition:

```terraform
condition ? value_if_true : value_if_false
```

Example:

```terraform
instance_type = var.environment == "production" ? "t3.medium" : "t3.micro"
```


### output :
* list the resources outputs created 

* syntax :
```
output "nameofoutput" {
  value = resource.resourcename
}
```
## Loops

Terraform loops create or configure multiple resources from a collection.

| Method | Purpose |
|---|---|
| `count` | Create multiple identical resources using an index |
| `for_each` | Create resources for items in a set or map |
| `dynamic` | Generate repeated nested configuration blocks |

### Count Example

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

### For Each Example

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

### Dynamic Block Example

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
