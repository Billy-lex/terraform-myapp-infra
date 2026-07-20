# ─── Internet Gateway ───
resource "aws_internet_gateway" "this" {
    vpc_id = var.vpc_id

    tags = {
    Name = "${var.env_prefix}-igw"
    }
}

# ─── NAT Gateway (in public subnet AZ-a, with EIP) ───
resource "aws_eip" "nat" {
  domain = "vpc"

    tags = {
    Name = "${var.env_prefix}-nat-eip"
    }
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

    tags = {
    Name = "${var.env_prefix}-nat-gw"
    }

  depends_on = [aws_internet_gateway.this]
}

# ─── Public Subnets (for ALB) — 2 subnets across 2 AZs ───
resource "aws_subnet" "public" {
  count = 2

  vpc_id                  = var.vpc_id
  cidr_block              = var.public_subnet_cidr_blocks[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.env_prefix}-public-subnet-${count.index + 1}"
    Tier = "public"
  }
}

# ─── Private Subnets for ASG (application) — 2 subnets across 2 AZs ───
resource "aws_subnet" "private_asg" {
  count = 2

  vpc_id            = var.vpc_id
  cidr_block        = var.private_asg_subnet_cidr_blocks[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.env_prefix}-private-asg-subnet-${count.index + 1}"
    Tier = "private-asg"
  }
}

# ─── Private Subnets for DB — 2 subnets across 2 AZs ───
resource "aws_subnet" "private_db" {
  count = 2

  vpc_id            = var.vpc_id
  cidr_block        = var.private_db_subnet_cidr_blocks[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.env_prefix}-private-db-subnet-${count.index + 1}"
    Tier = "private-db"
  }
}

# ─── Public Route Table (via IGW) ───
resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

    route {
        cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
    }

    tags = {
    Name = "${var.env_prefix}-public-rtb"
  }
}

resource "aws_route_table_association" "public" {
  count = 2

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# ─── Private Route Table (via NAT Gateway) ───
resource "aws_route_table" "private" {
  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${var.env_prefix}-private-rtb"
    }
}

# ─── Associate private route table with ASG subnets ───
resource "aws_route_table_association" "private_asg" {
  count = 2

  subnet_id      = aws_subnet.private_asg[count.index].id
  route_table_id = aws_route_table.private.id
}

# ─── Associate private route table with DB subnets ───
resource "aws_route_table_association" "private_db" {
  count = 2

  subnet_id      = aws_subnet.private_db[count.index].id
  route_table_id = aws_route_table.private.id
}
