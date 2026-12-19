resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = lookup(var.instance_type, terraform.workspace)

  tags = {
    Name = "HelloWorld-${terraform.workspace}"
  }
}
