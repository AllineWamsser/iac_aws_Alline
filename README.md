# Grocery Infrastructure on AWS (Terraform)

This project provisions a simple cloud infrastructure on *AWS* using *Terraform*.  
It was built as part of my *learning journey in Cloud & DevOps* 🚀  

---

##  Architecture Diagram

```mermaid
flowchart TD
    User[User / Browser] -->|HTTP:80| ALB[Application Load Balancer]
    ALB --> TG[Target Group]
    TG --> EC2[EC2 Instance]

    S3[(S3 Bucket)]

    subgraph SecurityGroups [Security Groups]
        SG1[ALB SG: allow HTTP 80]
        SG2[EC2 SG: allow SSH 22, HTTP 80]
    end

    ALB --> SG1
    EC2 --> SG2
    
```

## Architecture Components

EC2 Instance running inside a public subnet
Application Load Balancer (ALB) distributing traffic
Target Group registering the EC2 instance
Security Groups for ALB and EC2 (allowing HTTP/SSH traffic)
S3 Bucket for object storage
Key Pair for SSH access

## Requirements

Terraform >= 1.5
AWS Account + configured credentials (aws configure)
SSH key pair (public key for EC2)

## Variables (defined in variables.tf)

region
project_name
public_key
vpc_id
ami_id
instance_type
public_subnets (list of strings)

## Usage

Clone the repository

```bash
git clone https://github.com/AllineWamsser/terraform_aws.git
```

cd terraform_aws


Initialize Terraform
```bash
terraform init
```

Validate the code
```bash
terraform validate
```

Preview the execution plan
```bash
terraform plan
```

Apply the infrastructure
```bash
terraform apply
```

Destroy everything later
```bash
terraform destroy
```

## Learning Objectives

Through this project, I practiced:
Infrastructure as Code (IaC) with Terraform
Secure provisioning with IAM, Security Groups, SSH Keys
Working with AWS Core Services (EC2, S3, ALB)
Automating deployment workflows and managing state
Cloud cost-awareness: cleaning up resources to avoid unnecessary costs

## Notes

The S3 bucket name includes a random suffix to avoid conflicts.
Default ACL is set to private.
Remember to clean up (terraform destroy) to avoid unexpected AWS charges.