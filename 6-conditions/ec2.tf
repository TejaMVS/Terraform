resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.is_production ? "t3.large" : "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}
