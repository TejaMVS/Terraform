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
    key          = "provisioners-terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }

}

provider "aws" {
  region = "ap-southeast-2" # Example: Mumbai region (change as needed)

}
