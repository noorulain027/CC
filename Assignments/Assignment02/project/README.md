# Assignment 02: Deploy a Multi-Tier Web Stack with Terraform and Nginx

## 1. Project Overview

This project deploys a multi-tier web infrastructure on Amazon Web Services (AWS) using Terraform.

The infrastructure consists of one Nginx reverse proxy server and three Apache backend servers. Nginx manages incoming traffic, HTTPS communication, load balancing, caching, backend failover, and request rate limiting.

## 2. Project Architecture

| Component | Configuration |
|---|---|
| Cloud Provider | Amazon Web Services (AWS) |
| AWS Region | ap-southeast-1 (Singapore) |
| Availability Zone | ap-southeast-1a |
| Operating System | Amazon Linux 2023 |
| Instance Type | t3.micro |
| VPC CIDR | 10.0.0.0/16 |
| Subnet CIDR | 10.0.10.0/24 |

### EC2 Servers

| Server | Role | Web Server |
|---|---|---|
| nginx | Reverse Proxy | Nginx |
| web-1 | Primary Backend | Apache |
| web-2 | Primary Backend | Apache |
| web-3 | Backup Backend | Apache |

## 3. Project Structure

```text
Assignment02/
├── README.md
├── project/
│   ├── .gitignore
│   ├── README.md
│   ├── main.tf
│   ├── variables.tf
│   ├── locals.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   ├── modules/
│   │   ├── networking/
│   │   ├── security/
│   │   └── webserver/
│   └── scripts/
│       ├── apache-setup.sh
│       ├── nginx-setup.sh
│       └── backend-health-check.sh
└── screenshots/

```
## 4. Technologies Used

- Terraform
- AWS EC2
- AWS VPC and Security Groups
- Amazon Linux 2023
- Nginx
- Apache HTTP Server
- Bash scripting
- HTTPS and SSL/TLS
- Git and GitHub

## 5. Infrastructure Components

### Networking Module
- Creates and configures the VPC.
- Creates a public subnet.
- Creates an Internet Gateway.
- Configures the default route table.

### Security Module
- Creates a security group for the Nginx server.
- Allows public HTTP and HTTPS traffic.
- Restricts SSH access to the workstation IP.
- Allows backend HTTP traffic only from the Nginx security group.

### Webserver Module
- Uses reusable Terraform module configuration.
- Creates EC2 instances and individual key pairs.
- Configures public and private IP addresses.
- Enforces IMDSv2 for instance metadata access.
- Executes server setup scripts through user data.

## 6. Nginx Features

1. HTTPS using an SSL certificate.
2. Reverse proxy configuration.
3. Load balancing between web-1 and web-2.
4. web-3 configured as a backup backend.
5. Proxy caching with HIT and MISS responses.
6. Custom 404, 429, and 502 error pages.
7. Request rate limiting.
8. Automated backend health checks.
9. Security response headers.
10. HTTP-to-HTTPS redirection.

## 7. Prerequisites

- AWS account with configured credentials.
- AWS CLI installed and configured.
- Terraform installed.
- Ubuntu or WSL environment.
- SSH key pair.
- Git installed.

## 8. Deployment Instructions

Run these commands from the project directory.

### Step 1: Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars

### Step 2: Configure AWS Variables

Edit the variables file and provide the required configuration.

```bash
nano terraform.tfvars
