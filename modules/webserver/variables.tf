variable "env_prefix" {}
variable "my_ip" {}
variable "instance_type" {}
variable "public_key_location" {}
variable "vpc_id" {}
variable "image_name" {}
variable "subnet_id" {}
variable "avail_zone" {}
variable "alb_subnet_ids" {
    type = list(string)
    description = "Subnet IDs for ALB and ASG"
}
variable "asg_desired" {
    type = number
    default = 2
}
variable "asg_min" {
    type = number
    default = 1
}
variable "asg_max" {
    type = number
    default = 3
}