output "instance" {
    value = aws_instance.myapp-server
}

output "ami" {
    value = data.aws_ami.latest-amazon-linux-image
}

output "alb_dns_name" {
    value = aws_lb.myapp-alb.dns_name
}

output "asg_name" {
    value = aws_autoscaling_group.myapp-asg.name
}