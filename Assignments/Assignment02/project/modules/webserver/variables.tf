variable "env_prefix" {
  description = "Environment prefix used for resource names"
  type        = string
}

variable "instance_name" {
  description = "Name and role of the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the EC2 instance"
  type        = string
}

variable "subnet_id" {
  description = "Subnet where the EC2 instance will be launched"
  type        = string
}

variable "security_group_id" {
  description = "Security group attached to the EC2 instance"
  type        = string
}

variable "public_key" {
  description = "Path to the public SSH key"
  type        = string
}

variable "script_path" {
  description = "Path to the server bootstrap script"
  type        = string
}

variable "instance_suffix" {
  description = "Unique suffix for the EC2 key pair"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to the EC2 resources"
  type        = map(string)
}

variable "backend_private_ips" {
  description = "Private IP addresses of Apache backend servers"
  type        = list(string)
  default     = []
}
