
# Infrastructure on AWS (Terraform)

This infrastructure as code (IaC) project uses Terraform to provision a complete and scalable application on Amazon Web Services (AWS). The infrastructure is designed to support a backend application, including a database, a web server, and a load balancing system. 🚀  

# Application Architecture (AWS Resources)
The following resources were created and configured:

* Default VPC: The virtual network where the entire infrastructure is provisioned.
* Public Subnets (2): For the Application Load Balancer (ALB).
* Private Subnets (2): For the Auto Scaling Group (ASG) EC2 instances and the RDS database.
* ALB: Distributes incoming traffic to the EC2 instances.
* ASG: Automatically scales the number of EC2 instances based on CPU utilization.
* S3: Securely stores data.
* RDS: A secure and managed PostgreSQL database.
* CloudWatch & SNS: Monitor instance health and send email alerts

## Best Practices Implemented
* Unique Identifiers: The random_id resource was used to ensure the S3 bucket name is globally unique, avoiding naming conflicts.
* Dynamic AMI Lookup: Instead of using a fixed AMI ID, a data block was used to automatically find the latest Amazon Linux AMI in your region. This makes the code more flexible and prevents failures when a fixed AMI becomes obsolete
* Secrets Management: Sensitive variables (like database credentials and email addresses) are declared as sensitive in variables.tf. This prevents their values from being displayed in the Terraform plan or output, enhancing security.

---

##  Architecture Diagram

```mermaid
graph TD

    user[User]
    internet_gateway>Internet Gateway]
    alb(Application Load Balancer)
    asg(Auto Scaling Group)
    ec2_1[EC2 Web Server Instance]
    ec2_2[EC2 Web Server Instance]
    rds(RDS PostgreSQL)
    s3_bucket(S3 Bucket)
    cloudwatch(CloudWatch)
    sns(SNS Topic)
    email[[Alert Email]]
    
    subgraph VPC
        subgraph Public Subnets
            alb -- HTTP Traffic --> asg
        end
        subgraph Private Subnets
            asg -- HTTP Traffic --> ec2_1
            asg -- HTTP Traffic --> ec2_2
            ec2_1 -- Connection --> rds
            ec2_2 -- Connection --> rds
            ec2_1 -- Upload/Download --> s3_bucket
            ec2_2 -- Upload/Download --> s3_bucket
        end
    end
    
    user -- Internet --> internet_gateway
    internet_gateway -- HTTP Traffic --> alb
    
    ec2_1 -- Logs --> cloudwatch
    ec2_2 -- Logs --> cloudwatch
    cloudwatch -- Alarms --> sns
    sns -- Notification --> email

```

## Architecture Components

* Application Load Balancer (ALB) distributing traffic
* Target Group registering the EC2 instance
* Security Groups for ALB and EC2 (allowing HTTP/SSH traffic)
* S3 Bucket for object storage
* Key Pair for SSH access

## Requirements

* Terraform: Version 1.0 or higher installed.
* AWS CLI: Configured with credentials for your AWS account.
* SSH Key: An SSH key pair created for the region.
* Node.js and PM2: Installed for the user_data script to function.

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
<<<<<<< HEAD
Infrastructure as Code (IaC) with Terraform
Secure provisioning with IAM, Security Groups, SSH Keys
Working with AWS Core Services (EC2, S3, ALB)
Automating deployment workflows and managing state
Cloud cost-awareness: cleaning up resources to avoid unnecessary costs

## Notes

The S3 bucket name includes a random suffix to avoid conflicts.
Default ACL is set to private.
Remember to clean up (terraform destroy) to avoid unexpected AWS charges.
=======
* Infrastructure as Code (IaC) with Terraform
* Secure provisioning with IAM, Security Groups, SSH Keys
* Working with AWS Core Services (EC2, S3, ALB)
* Automating deployment workflows and managing state
* Cloud cost-awareness: cleaning up resources to avoid unnecessary costs

## Notes

* The S3 bucket name includes a random suffix to avoid conflicts.
* Default ACL is set to private.
* Remember to clean up (terraform destroy) to avoid unexpected AWS charges.
>>>>>>> 345ba1f (feat: Add Project Infrastructure)
