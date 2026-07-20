provider "aws" {
  region = "us-east-1"
}

terraform {
    required_version = ">= 0.12"
    backend "s3" {
        bucket = "myapp-terraform-state-bucket123"
        key = "myapp/state.tfstate"
        region = "us-east-1"
        use_lockfile = true
        encrypt = true
    }
}

resource "aws_vpc" "myapp-vpc" {
  cidr_block = var.vpc_cidr_block

  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

module "myapp-subnet" {
  source = "./modules/subnet"

  vpc_id                         = aws_vpc.myapp-vpc.id
  env_prefix                     = var.env_prefix
  availability_zones             = var.availability_zones
  public_subnet_cidr_blocks      = var.public_subnet_cidr_blocks
  private_asg_subnet_cidr_blocks = var.private_asg_subnet_cidr_blocks
  private_db_subnet_cidr_blocks  = var.private_db_subnet_cidr_blocks
}

module "myapp-webserver" {
  source = "./modules/webserver"

  env_prefix          = var.env_prefix
  my_ip               = var.my_ip
  instance_type       = var.instance_type
  public_key_location = var.public_key_location
  vpc_id              = aws_vpc.myapp-vpc.id
  image_name          = var.image_name
  alb_subnet_ids      = module.myapp-subnet.public_subnet_ids
  asg_subnet_ids      = module.myapp-subnet.private_asg_subnet_ids
  asg_desired         = var.asg_desired
  asg_min             = var.asg_min
  asg_max             = var.asg_max
}

module "myapp-database" {
  source = "./modules/database"

  env_prefix              = var.env_prefix
  vpc_id                  = aws_vpc.myapp-vpc.id
  subnet_ids              = module.myapp-subnet.private_db_subnet_ids
  allowed_security_groups = [module.myapp-webserver.myapp-sg-id]
  db_username             = var.db_username
  db_password             = var.db_password
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  db_name                 = var.db_name
  skip_final_snapshot     = var.db_skip_final_snapshot
}
