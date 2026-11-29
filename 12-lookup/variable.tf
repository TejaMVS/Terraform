variable "instance_type" {
    type = string
    default = "t3.micro"
}

/* variable "instance_name" {
    type = list
    default =["expense-frontend", "expense-backend", "expense-database"]
} */

variable "instance_name" {
    type = set(string)
    default =["expense-frontend", "expense-backend", "expense-database"]
}

variable "domain_name" {
    type = string 
    default = "krishna26s1.online"
  
}

variable "zone_id" {
    type = string 
    default = "Z03257225MP3WGNKIIPO"
}