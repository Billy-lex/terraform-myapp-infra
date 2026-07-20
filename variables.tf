variable vpc_cird_block {}
variable subnet_cird_block {}
variable avail_zone {}
variable env_prefix {}
variable my_ip{}
variable instance_type {}
variable public_key_location {}
variable "image_name" {}
variable "subnet_2_cird_block" {}
variable avail_zone_2 {}
variable "asg_desired" {}
variable "asg_min" {}
variable "asg_max" {}

# --- Database variables ---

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