module "ec2" {
    source = "../19-terraform-ec2-module"
    ami_id = "ami-0705fe1e9a50e0d57"
    instance_type = "t3.small"
}