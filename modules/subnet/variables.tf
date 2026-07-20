variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix for resource naming"
  type        = string
}

variable "availability_zones" {
  description = "List of 2 availability zones"
  type        = list(string)
}

variable "public_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 public subnets (ALB)"
  type        = list(string)
}

variable "private_asg_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 private subnets (ASG)"
  type        = list(string)
}

variable "private_db_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 private subnets (DB)"
  type        = list(string)
}
