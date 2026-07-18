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
    cidr_block = var.vpc_cird_block
    tags = {
        Name = "${var.env_prefix}-vpc"
    }

}

module "myapp-subnet" {
    source = "./modules/subnet"
    subnet_cird_block = var.subnet_cird_block
    vpc_id = aws_vpc.myapp-vpc.id
    avail_zone = var.avail_zone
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
    image_name =var.image_name
    subnet_id = module.myapp-subnet.subnet-1.id
}