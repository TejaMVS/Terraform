resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.allow_all.id]
  tags = {
    Name = "HelloWorld"
  }
}
