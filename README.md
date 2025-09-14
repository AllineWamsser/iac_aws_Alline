# Grocery Infrastructure on AWS (Terraform)

This infrastructure as code (IaC) project uses Terraform to provision a complete and scalable application on Amazon Web Services (AWS). The infrastructure is designed to support a backend application, including a database, a web server, and a load balancing system.
 🚀  
Application Architecture (AWS Resources)
The following resources were created and configured:
* VPC, Subnets, Internet Gateway, and Route Tables: The foundation of a secure and isolated network.
* Security Groups: Firewall controls to secure traffic between the application and the database.
* EC2 Instance: A virtual machine to host the backend of the application. 
* S3 Bucket: File storage for the application. A random suffix was added to the bucket name to ensure it is globally unique.
* Application Load Balancer (ALB) and Target Group: Distributes incoming traffic across EC2 instances, ensuring high availability.
* Auto Scaling Group (ASG): Ensures that the number of application instances can be automatically adjusted to handle traffic demand.
* RDS (PostgreSQL): A managed relational database for data storage.
* IAM Role and Instance Profile: Manages permissions for the EC2 instance, allowing it to access the S3 bucket.

## Best Practices Implemented
* Unique Identifiers: The random_id resource was used to ensure the S3 bucket name is globally unique, avoiding naming conflicts. This is a standard Terraform practice for resources witglobally unique names.
* Dynamic AMI Lookup: Instead of using a fixed AMI ID, a data block was used to automatically find the latest Amazon Linux AMI in your region. This makes the code more flexible and prevents failures when a fixed AMI becomes obsolete.
* Secrets Management: Sensitive variables (like the public key and database credentials) were moved to a .tfvars file, which is configured not to be committed to Git. A .gitignore file was set up to prevent these credentials from being accidentally uploaded to a public repository.
---

##  Architecture Diagram

```mermaid
graph TD
    subgraph "Região AWS (eu-central-1)"
        subgraph "VPC Principal"
            subgraph "Subnets Públicas"
                UserTraffic[Tráfego do Usuário] --> ALB[ALB];
                ALB --> ASG[Grupo de Auto Scaling];
                ASG --> EC2[Instâncias EC2];
            end

            subgraph "Subnets Privadas"
                EC2 --> DB[RDS PostgreSQL];
            end
        end

        EC2 -- Armazenamento de Arquivos --> S3[S3 Bucket];
        EC2 -- Permissões --> IAM[IAM Role/Profile];
        IAM -- Acesso ao Bucket --> S3;
    end
    
    style UserTraffic fill:#f9f,stroke:#333,stroke-width:2px;
    style ALB fill:#cff,stroke:#333,stroke-width:2px;
    style EC2 fill:#cfc,stroke:#333,stroke-width:2px;
    style DB fill:#fcc,stroke:#333,stroke-width:2px;
    style S3 fill:#ccf,stroke:#333,stroke-width:2px;
    style IAM fill:#e6e6e6,stroke:#333,stroke-width:2px; 
```

## Architecture Components

* EC2 Instance running inside a public subnet
* Application Load Balancer (ALB) distributing traffic
* Target Group registering the EC2 instance
* Security Groups for ALB and EC2 (allowing HTTP/SSH traffic)
* S3 Bucket for object storage
* Key Pair for SSH access

## Requirements

Terraform >= 1.5
AWS Account + configured credentials (aws configure)
SSH key pair (public key for EC2)

## Variables (defined in variables.tf)

* region
* project_name
* public_key
* vpc_id
* ami_id
* instance_type
* public_subnets (list of strings)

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