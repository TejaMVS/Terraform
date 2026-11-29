data "aws_ami" "RHEL-approved-ami" {
  most_recent      = true
  owners           = ["3543544342"]

  filter {
    name   = "name"
    values = ["RHEL-approved-DevOps"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

