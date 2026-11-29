resource "aws_instance" "test" {
  ami           = data.aws_ami.RHEL-approved-ami.id
  instance_type = var.is_production ? "t3.large" : "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}
