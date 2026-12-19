# Terraform User Data and Provisioners

Terraform can run setup tasks when infrastructure is created.

## User Data

User data runs commands on an EC2 instance during its initial boot.

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
  EOF

  tags = {
    Name = "ExampleServer"
  }
}
```

User data is commonly used to install software and configure services after an EC2 instance is created.

## Provisioners

Provisioners execute actions after Terraform creates or destroys a resource.

| Provisioner | Purpose |
|---|---|
| `file` | Copy files to a remote or local system |
| `local-exec` | Execute a command on the machine where Terraform runs |
| `remote-exec` | Execute commands on the remote resource |

Provisioners run during creation or destruction. They do not run when Terraform updates only existing configuration values.

Provisioners should be used only for actions that cannot be handled by Terraform resources or other configuration tools.

### File Provisioner

The `file` provisioner copies a file or directory to a remote resource.

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"
  key_name      = "my-key"

  provisioner "file" {
    source      = "setup.sh"
    destination = "/tmp/setup.sh"

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file("${path.module}/my-key.pem")
      host        = self.public_ip
    }
  }
}
```

### Local-Exec Provisioner

The `local-exec` provisioner runs a command locally.

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"

  provisioner "local-exec" {
    command = "echo ${self.public_ip} > instance-ip.txt"
  }
}
```

### Remote-Exec Provisioner

The `remote-exec` provisioner runs commands on the remote resource.

```terraform
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"
  key_name      = "my-key"

  provisioner "remote-exec" {
    inline = [
      "sudo yum update -y",
      "sudo yum install -y nginx",
      "sudo systemctl start nginx"
    ]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file("${path.module}/my-key.pem")
      host        = self.public_ip
    }
  }
}
```

* when condition in provisioners 