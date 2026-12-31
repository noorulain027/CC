# Assignment 02 – AWS Multi-Tier Web Application Deployment Using Terraform

## 1. Project Overview

This project demonstrates the deployment of a multi-tier web application on Amazon Web Services (AWS) using Terraform.

The architecture consists of an Nginx reverse proxy server and three backend web servers. Nginx handles incoming client requests and distributes traffic across the backend servers.

Terraform is used to automate the creation and management of AWS infrastructure through Infrastructure as Code (IaC).

## 2. Project Objectives

- Create AWS infrastructure using Terraform.
- Configure a Virtual Private Cloud (VPC).
- Deploy an Nginx reverse proxy server.
- Deploy three backend web servers.
- Configure load balancing between backend servers.
- Implement backend failover and recovery.
- Configure HTTPS using SSL/TLS.
- Implement caching and request rate limiting.
- Configure health checks and custom error pages.
- Apply security best practices.

## 3. Architecture

**Client → Nginx Reverse Proxy → Backend Web Servers**

### Main Components

- AWS VPC and subnet
- Internet Gateway
- Nginx reverse proxy server
- Three Apache backend servers
- AWS Security Groups
- Terraform infrastructure configuration

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure automation |
| Nginx | Reverse proxy |
| Apache | Backend web servers |
| Linux | Server operating system |
| Bash | Automation scripts |
| SSH | Secure remote access |
| SSL/TLS | HTTPS communication |

## 5. Project Structure

```text
Assignment02/
│
├── README.md
│
└── project/
    ├── .gitignore
    ├── .terraform.lock.hcl
    ├── main.tf
    ├── variables.tf
    ├── locals.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    │
    ├── modules/
    │   ├── networking/
    │   ├── security/
    │   └── webserver/
    │
    └── scripts/
        ├── nginx-setup.sh
        ├── apache-setup.sh
        └── backend-health-check.sh
```

## 6. Features Implemented

1. Automated AWS infrastructure provisioning.
2. Nginx reverse proxy configuration.
3. Three backend web servers.
4. Load balancing between backend servers.
5. Backend failover and recovery.
6. HTTPS using a self-signed SSL certificate.
7. HTTP-to-HTTPS redirection.
8. Proxy caching.
9. Custom 404, 429, and 502 error pages.
10. Request rate limiting.
11. Backend health checks.
12. Security response headers.

## 7. Prerequisites

- AWS account
- AWS CLI
- Terraform
- Ubuntu or WSL environment
- Git
- SSH key pair
- Configured AWS credentials

## 8. Deployment Instructions

### Step 1: Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

### Step 2: Edit Configuration

```bash
nano terraform.tfvars
```

Configure the AWS region, availability zone, AMI ID, instance type, network settings, SSH public key, and backend server details.

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Format and Validate

```bash
terraform fmt -recursive
terraform validate
```

### Step 5: Review Deployment Plan

```bash
terraform plan
```

### Step 6: Deploy Infrastructure

```bash
terraform apply
```

Review the plan and confirm the deployment when prompted.

### Step 7: View Terraform Outputs

```bash
terraform output
```

## 9. Testing and Verification

The following tests are performed to verify the deployment:

- EC2 instance status verification.
- Nginx service status verification.
- Nginx configuration testing.
- Backend webpage accessibility.
- Load balancing between backend servers.
- Backend failover testing.
- Backend recovery testing.
- HTTPS and SSL verification.
- Health endpoint testing.
- Request rate limiting verification.
- Custom error page verification.

## 10. Security Configuration

The project includes the following security measures:

- SSH access restricted to the administrator's public IP.
- HTTP and HTTPS traffic controlled through Security Groups.
- Backend access restricted to the Nginx server.
- HTTPS encryption using SSL/TLS.
- Security response headers.
- Request rate limiting.
- Restricted network access between application components.

## 11. Expected Results

After successful deployment:

- AWS infrastructure is provisioned using Terraform.
- Nginx handles incoming client requests.
- Backend servers serve application webpages.
- Requests are distributed across available backend servers.
- Healthy backend servers handle requests during failures.
- HTTPS access is available.
- Health checks and rate limiting work as configured.

## 12. Cleanup

After completing all testing and capturing the required screenshots, the AWS resources can be removed using:

```bash
terraform destroy
```

Review all resources before confirming destruction.

**Important:** Do not run this command until all assignment requirements and screenshots are completed.

## 13. Conclusion

This project demonstrates the practical implementation of Infrastructure as Code using Terraform and AWS. It provides hands-on experience with cloud infrastructure, networking, reverse proxy configuration, backend load balancing, failover, HTTPS, health checks, and security configurations.

