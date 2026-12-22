## Multi environment management 
### Workspace 
* terraform workspace list 
* terraform workspace new <workspacename>
* terraform workspace select <workspacename>
* terraform.workspace --> special variable 

```
## ec2.tf
resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = lookup(var.instance_type, terraform.workspace)

  tags = {
    Name = "HelloWorld-${terraform.workspace}"
  }
}

### provider.tf
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    bucket       = "terraform-state-bucket-26s1"
    key          = "workspace-terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }

}

provider "aws" {
  region = "ap-southeast-2" # Example: Mumbai region (change as needed)

}

## variable.tf:

variable "instance_type" {
    default = {
        dev = "t3.micro"
        prod = "t3.medium"
    }
}
```

#### Advantages :
* Same code base across all environment 

#### Disadvantages :
* Chances of running ```terraform apply ``` in wormg workspace 
* Generally the infra size wont be same for dev and prod 
* Change in one environment is equal to change in all environments. there is no code isolation 


### Terraform Multi-Environment `.tfvars` Folder Structure

```text
terraform-infra/
├── main.tf                     # Core infrastructure resources (EC2, VPC, RDS, etc.)
├── variables.tf                # Input variable declarations (types, descriptions, defaults)
├── outputs.tf                  # Output values
├── providers.tf                # Cloud provider configuration (e.g., AWS region)
├── backend.tf                  # Partial remote backend block (e.g., empty S3 backend)
├── .gitignore                  # Ignores .terraform/, *.tfstate, and secret .tfvars
├── scripts/                    # External bootstrap & provisioning scripts
│   └── setup.sh
└── environments/               # Environment-specific variable & backend configs
    ├── dev/
    │   ├── dev.tfvars          # Dev resource values (t3.micro, smaller sizes)
    │   └── dev.s3.tfbackend    # Dev S3 bucket & state key configuration
    ├── staging/
    │   ├── staging.tfvars      # Staging resource values
    │   └── staging.s3.tfbackend
    └── prod/
        ├── prod.tfvars         # Production resource values (Multi-AZ, larger sizes)
        └── prod.s3.tfbackend   # Prod S3 bucket & state key configuration
```

### Usage Commands

```bash
# 1. Initialize the S3 backend for the target environment (e.g., dev)
terraform init -reconfigure -backend-config="environments/dev/dev.s3.tfbackend"

# 2. Preview infrastructure changes using the environment's .tfvars file
terraform plan -var-file="environments/dev/dev.tfvars"

# 3. Apply changes to the target environment
terraform apply -var-file="environments/dev/dev.tfvars"
```

### Key Organization Rules
* **Root `.tf` files stay DRY:** Never hardcode environment-specific values in `main.tf`; reference `var.<name>` instead.
* **Pair `.tfvars` with `.tfbackend`:** Keeping `dev.tfvars` alongside `dev.s3.tfbackend` prevents accidentally applying `dev` variables against a `prod` state file.
* **Exclude sensitive `.tfvars` from Git:** Add `*.tfvars` (or `*.secret.tfvars`) to `.gitignore` and commit a `terraform.tfvars.example` template with dummy values for teammates.
* Set up a parameterized CI/CD pipeline with options to select the environment and action (plan/apply). The pipeline should use the matching state file and variables file for the selected environment, managed through the backend automation.


### Seperate repos for each environment 
* Same repeated code 
* environment fully isolated 


### terraform modules :
* Terraform modules helps us to reuse the code same like function

#### Basic Terraform Module Structure

```text
terraform-project/
├── main.tf                  # Root caller that invokes the module
├── providers.tf             # Cloud provider configuration (AWS, Azure, etc.)
└── modules/
    └── web-server/          # Reusable module directory
        ├── main.tf          # Resources created by this module
        ├── variables.tf     # Inputs accepted by this module
        └── outputs.tf       # Outputs returned to the root caller
```

### Minimal Code Example

#### 1. Module Files (`modules/web-server/`)

* **`variables.tf`**
  ```hcl
  variable "instance_type" {
    type = string
  }
  ```

* **`main.tf`**
  ```hcl
  resource "aws_instance" "this" {
    ami           = "ami-0c55b159cbfafe1f0"
    instance_type = var.instance_type
  }
  ```

* **`outputs.tf`**
  ```hcl
  output "public_ip" {
    value = aws_instance.this.public_ip
  }
  ```

#### 2. Root Caller (`main.tf`)

```hcl
module "app_server" {
  source        = "./modules/web-server"
  instance_type = "t3.micro"
}

output "server_ip" {
  value = module.app_server.public_ip
}
```

### Key Rules
* **Three core files:** Every module needs `main.tf`, `variables.tf`, and `outputs.tf`.
* **Root-only providers & backend:** Keep `provider` and `backend` blocks in the root directory—never inside `modules/`.
