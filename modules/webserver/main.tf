resource "aws_security_group" "myapp-sg" {
  vpc_id = var.vpc_id
  name   = "myapp-sg"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb-sg.id]
  }
  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }
  tags = {
    Name = "${var.env_prefix}-myapp-sg"
  }
}

resource "aws_security_group" "alb-sg" {
  vpc_id = var.vpc_id
  name   = "alb-sg"
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }
  tags = {
    Name = "${var.env_prefix}-alb-sg"
  }
}

data "aws_ami" "latest-amazon-linux-image" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = [var.image_name]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "ssh-key" {
  key_name   = "${var.env_prefix}-key"
  public_key = file(var.public_key_location)
}

# --- SSM IAM Role for EC2 ---
resource "aws_iam_role" "ssm_role" {
  name = "${var.env_prefix}-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.env_prefix}-ssm-role"
  }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_profile" {
  name = "${var.env_prefix}-ssm-profile"
  role = aws_iam_role.ssm_role.name
}

# resource "aws_instance" "myapp-server" {
#     ami = data.aws_ami.latest-amazon-linux-image.id
#     instance_type = var.instance_type
#     subnet_id = var.subnet_id
#     vpc_security_group_ids = [aws_security_group.myapp-sg.id]
#     availability_zone = var.avail_zone
#     associate_public_ip_address = true
#     key_name = aws_key_pair.ssh-key.key_name
#     user_data = file("${path.module}/user_data.sh")
#     tags = {
#         Name = "${var.env_prefix}-server"
#     }
# }

# --- ALB ---
resource "aws_lb" "myapp-alb" {
  name               = "${var.env_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb-sg.id]
  subnets            = var.alb_subnet_ids

  tags = {
    Name = "${var.env_prefix}-alb"
  }
}

resource "aws_lb_target_group" "myapp-tg" {
  name     = "${var.env_prefix}-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name = "${var.env_prefix}-tg"
  }
}

resource "aws_lb_listener" "myapp-listener" {
  load_balancer_arn = aws_lb.myapp-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myapp-tg.arn
  }
}

# --- Launch Template ---
resource "aws_launch_template" "myapp-lt" {
  name_prefix            = "${var.env_prefix}-lt-"
  image_id               = data.aws_ami.latest-amazon-linux-image.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.ssh-key.key_name
  iam_instance_profile {
    arn = aws_iam_instance_profile.ssm_profile.arn
  }

  vpc_security_group_ids = [aws_security_group.myapp-sg.id]

  user_data = base64encode(file("${path.module}/user_data.sh"))

  network_interfaces {
    associate_public_ip_address = false
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.env_prefix}-asg-instance"
    }
  }
}

# --- Auto Scaling Group ---
resource "aws_autoscaling_group" "myapp-asg" {
  name                = "${var.env_prefix}-asg"
  desired_capacity    = var.asg_desired
  min_size            = var.asg_min
  max_size            = var.asg_max
  vpc_zone_identifier = var.asg_subnet_ids

  launch_template {
    id      = aws_launch_template.myapp-lt.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.myapp-tg.arn]

  tag {
    key                 = "Name"
    value               = "${var.env_prefix}-asg-instance"
    propagate_at_launch = true
  }
}