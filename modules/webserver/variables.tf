variable "env_prefix" {
  description = "Environment prefix for resource naming"
  type        = string
}

variable "my_ip" {
  description = "CIDR block for SSH access"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_key_location" {
  description = "Path to SSH public key file"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "image_name" {
  description = "AMI name filter"
  type        = string
}

variable "alb_subnet_ids" {
  description = "Subnet IDs for ALB (public subnets)"
  type        = list(string)
}

variable "asg_subnet_ids" {
  description = "Subnet IDs for ASG instances (private subnets)"
  type        = list(string)
}

variable "asg_desired" {
  description = "Desired capacity for ASG"
  type        = number
  default     = 2
}

variable "asg_min" {
  description = "Minimum capacity for ASG"
  type        = number
  default     = 1
}

variable "asg_max" {
  description = "Maximum capacity for ASG"
  type        = number
  default     = 3
}