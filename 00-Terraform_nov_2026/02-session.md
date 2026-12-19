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
