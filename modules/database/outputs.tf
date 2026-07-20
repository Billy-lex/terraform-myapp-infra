output "db_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.this.id
}

output "db_endpoint" {
  description = "Connection endpoint of the RDS instance"
  value       = aws_db_instance.this.endpoint
}

output "db_address" {
  description = "Hostname of the RDS instance"
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port the database is listening on"
  value       = aws_db_instance.this.port
}

output "db_security_group_id" {
  description = "Security group ID for the database"
  value       = aws_security_group.db-sg.id
}
