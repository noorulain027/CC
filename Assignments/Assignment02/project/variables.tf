
variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet and EC2 instances"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI ID"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "The VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block for the public subnet"
  type        = string

  validation {
    condition = try(
      cidrnetmask(var.subnet_cidr_block) != "" &&
      tonumber(split("/", var.subnet_cidr_block)[1]) >= tonumber(split("/", var.vpc_cidr_block)[1]) &&
      cidrsubnet(
        var.vpc_cidr_block,
        tonumber(split("/", var.subnet_cidr_block)[1]) - tonumber(split("/", var.vpc_cidr_block)[1]),
        floor(
          (
            sum([
              for i, octet in split(".", cidrhost(var.subnet_cidr_block, 0)) :
              tonumber(octet) * pow(256, 3 - i)
            ]) -
            sum([
              for i, octet in split(".", cidrhost(var.vpc_cidr_block, 0)) :
              tonumber(octet) * pow(256, 3 - i)
            ])
          ) / pow(2, 32 - tonumber(split("/", var.subnet_cidr_block)[1]))
        )
      ) == var.subnet_cidr_block,
      false
    )

    error_message = "The subnet CIDR must be a valid IPv4 CIDR block contained within the VPC CIDR."
  }
}

variable "env_prefix" {
  description = "Unique prefix used to name and tag assignment resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for all servers"
  type        = string
}

variable "public_key" {
  description = "Path to the public SSH key"
  type        = string
}

variable "backend_servers" {
  description = "List of Apache backend server configurations"

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))

  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      toset([for server in var.backend_servers : server.name]) == toset(["web-1", "web-2", "web-3"]) &&
      length(distinct([for server in var.backend_servers : server.suffix])) == 3
    )

    error_message = "Exactly three backends with distinct names web-1, web-2, and web-3 are required."
  }
}
