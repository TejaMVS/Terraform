locals {
  instance_name = "${var.project}-${var.service}"
  # Locals are not overridden like variables 
  all_tags = merge(var.common_tags, var.ec2_tags)
}


resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.instance_type

  tags = local.all_tags
}
