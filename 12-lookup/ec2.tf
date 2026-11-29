/* resource "aws_instance" "test" {
  count         = 3
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.instance_type

  tags = {
    Name = "expense"
  }
} */


resource "aws_instance" "test" {
  for_each = var.instance_name
  ami           = "ami-0705fe1e9a50e0d57"  
  instance_type = var.instance_type

  tags = {
    Name = each.key
    
    }
}