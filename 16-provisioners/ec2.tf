locals {
  instance_name = "${var.project}-${var.service}"
  # Locals are not overridden like variables 
  all_tags = merge(var.common_tags, var.ec2_tags)
}


resource "aws_instance" "test" {
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.instance_type
  key_name = "opem"
  vpc_security_group_ids = [aws_security_group.allow_all.id]

  provisioner "local-exec" {
    command = "echo The server's IP addresses privateip: ${self.private_ip}  publicip: ${self.public_ip}"
    on_failure = continue
  }

    provisioner "remote-exec" {
    inline = [
      "sudo dnf install nginx -y ",
    ]

    connection {
      type     = "ssh"
      user     = "ec2-user"
      private_key = file("./opem.pem")
      # password = var.admin_password
      host     = self.public_ip
  }
  }

  tags = local.all_tags
}
