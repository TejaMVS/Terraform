variable "ami_id" {
    type = string
}

variable "instance_type" {
    type = string
}


variable "environment" {
    type =  string
}

variable "project" {
    type = string
}

variable "tags" {
    type = map
    default = {}
}