variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "my_ip" {
  description = "Public IP address of the user's workstation in CIDR notation"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix used for resource names and tags"
  type        = string
}
