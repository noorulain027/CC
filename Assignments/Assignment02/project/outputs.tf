output "vpc_id" {
  description = "ID of the application VPC"
  value       = aws_vpc.myapp_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.networking.subnet_id
}

output "nginx_instance_id" {
  description = "ID of the Nginx proxy instance"
  value       = module.nginx.instance_id
}

output "nginx_public_ip" {
  description = "Public IP address of the Nginx proxy"
  value       = module.nginx.public_ip
}

output "backend_instance_ids" {
  description = "IDs of the Apache backend instances"
  value       = { for name, server in module.backend_servers : name => server.instance_id }
}

output "backend_public_ips" {
  description = "Public IP addresses of the Apache backend instances"
  value       = { for name, server in module.backend_servers : name => server.public_ip }
}

output "backend_private_ips" {
  description = "Private IP addresses of the Apache backend instances"
  value       = { for name, server in module.backend_servers : name => server.private_ip }
}
