variable "instance_type" {
    type = string
    default = "t3.small"
}

variable "project" {
    type = string
    default = "expense"
}

variable "service" {
    type = string
    default = "frontend"
}

/* variable "instance_name" {
    type = string
    default = ${var.project}-${var.service}
} */

variable "common_tags" {
    default = {
    project = "expense"
    terraform = "true"
    }
}

variable "ec2_tags" {
    default = {
        type = "frontend"
        Name = "expense-frontend"
    }
}