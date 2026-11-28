resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"
  instance_type = "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}
