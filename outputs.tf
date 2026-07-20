output "aws_ami_id" {
    value = module.myapp-webserver.ami.id
}

output "ec2_public_ip" {
    value = module.myapp-webserver.instance.public_ip
}

output "db_endpoint" {
  value       = module.myapp-database.db_endpoint
  description = "RDS database connection endpoint"
}

output "db_address" {
  value       = module.myapp-database.db_address
  description = "RDS database hostname"
}

output "db_port" {
  value       = module.myapp-database.db_port
  description = "RDS database port"
}