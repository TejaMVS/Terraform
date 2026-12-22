module "ec2" {
  source = "../21-ec2-module"
  ami_id = var.ami_id
  instance_type = var.instance_type
  environment = var.environment
  project = var.project 
  
  tags = {
    Name = "${var.project}-${var.environment}"
  }
}

