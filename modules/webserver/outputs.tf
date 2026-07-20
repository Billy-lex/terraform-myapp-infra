output "asg_arn" {
  value = aws_autoscaling_group.myapp-asg.arn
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

output "myapp-sg-id" {
  description = "Security group ID for the web application"
  value       = aws_security_group.myapp-sg.id
}