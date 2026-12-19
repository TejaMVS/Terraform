resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.instance_type

  tags = {
    Name = "HelloWorld-${var.environment}"
  }
}
