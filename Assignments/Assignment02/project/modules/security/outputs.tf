output "nginx_security_group_id" {
  description = "ID of the Nginx security group"
  value       = aws_security_group.nginx_sg.id
}

output "backend_security_group_id" {
  description = "ID of the Apache backend security group"
  value       = aws_security_group.backend_sg.id
}
