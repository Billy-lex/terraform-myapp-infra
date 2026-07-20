provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "myapp-vpc" {
    cidr_block = var.vpc_cird_block
    tags = {
        Name = "${var.env_prefix}-vpc"
    }

}

module "myapp-subnet" {
    source = "./modules/subnet"
    subnet_cird_block = var.subnet_cird_block
    subnet_2_cidr_block = var.subnet_2_cird_block
    vpc_id = aws_vpc.myapp-vpc.id
    avail_zone = var.avail_zone
    avail_zone_2 = var.avail_zone_2
    env_prefix = var.env_prefix
    default_route_table_id = aws_vpc.myapp-vpc.default_route_table_id
}

module "myapp-webserver" {
    source = "./modules/webserver"
    env_prefix = var.env_prefix
    my_ip = var.my_ip
    avail_zone = var.avail_zone
    instance_type = var.instance_type
    public_key_location = var.public_key_location
    vpc_id = aws_vpc.myapp-vpc.id
    image_name = var.image_name
    subnet_id = module.myapp-subnet.subnet-1.id
    alb_subnet_ids = [module.myapp-subnet.subnet-1.id, module.myapp-subnet.subnet-2.id]
    asg_desired = var.asg_desired
    asg_max = var.asg_max
    asg_min = var.asg_min
}

module "myapp-database" {
    source                      = "./modules/database"
    env_prefix                  = var.env_prefix
    vpc_id                      = aws_vpc.myapp-vpc.id
    subnet_ids                  = [module.myapp-subnet.subnet-1.id, module.myapp-subnet.subnet-2.id]
    allowed_security_groups     = [module.myapp-webserver.myapp-sg-id]
    db_username                 = var.db_username
    db_password                 = var.db_password
    instance_class              = var.db_instance_class
    allocated_storage           = var.db_allocated_storage
    db_name                     = var.db_name
    skip_final_snapshot         = var.db_skip_final_snapshot
}