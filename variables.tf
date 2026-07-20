# ─── VPC & Networking ───

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of 2 availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 public subnets (ALB)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_asg_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 private subnets (ASG)"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "private_db_subnet_cidr_blocks" {
  description = "CIDR blocks for 2 private subnets (DB)"
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24"]
}

# ─── General ───

variable "env_prefix" {
  description = "Environment prefix for resource naming"
  type        = string
  default     = "dev"
}

variable "my_ip" {
  description = "Your IP address for SSH access (CIDR format)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "public_key_location" {
  description = "Path to the SSH public key file"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "image_name" {
  description = "AMI name filter"
  type        = string
  default     = "al2023-ami-*-x86_64"
}

# ─── ASG ───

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

# ─── Database ───

variable "db_username" {
  description = "Master username for RDS database"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Master password for RDS database"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
  default     = "mydb"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot on RDS deletion"
  type        = bool
  default     = true
}
