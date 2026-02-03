# 3-Tier AWS Infrastructure (Manual CLI Project)

This project demonstrates  small-scale, real-world **3tier AWS Infrastructure** deployed manually using the AWS CLI.  
It includes networking, compute, database, storage, messaging, monitoring, scaling, IAM, and security components.

The main objective of this project is to understand and implement the core workflow of a real-world **3tier Infrastructure**, focusing on traffic-flow, isolation, security boundaries, and scalability.

-- Design Choices --
To keep the project focused and beginner-appropriate, the following services are intentionally excluded:
- Route 53
- CloudFront
- WAF
- Client VPN
- VPC Endpoint & Bucket Endpoint
- KMS
- SSM Manager 
etc

These services are commonly used in larger production environments.
This project emphasizes how the core infrastructure works, not advanced edge optimizations.  
---

## 1. Networking (VPC)
- Custom VPC with restricted CIDR block (limited IP range)
- 6 Subnets across 2 Availability Zones (ap-south-1a , ap-south-1b) :
  - 2 Public Subnets (1 per AZ)
  - 4 Private Subnets (2 per AZ for APP and DB)
- Internet Gateway for public access
- NAT Gateway for private subnet outbound traffic
- 3 Route Tables (Bastion-rt, Private-App-rt, Private-DB-rt)


---
## 2. SecurityGroups 
- i) Bastion-EC2 Security Group
   - Inbound:
     - SSH (22) from Local-Machine IP
 

- ii) ALB Security Group
  - Inbound:
    - HTTPS (443) from 0.0.0.0/0
    - HTTP (80) from 0.0.0.0/0
    - SSH (22) from Bastion-EC2 Sg
  - Outbound:
    - All traffic allowed

- iii) App-sg Tier Security Groups
  - Inbound:
    - HTTP (80) from ALB SG
    - SSH (22) from ALB SG
  - Outbound:
    - All traffic allowed (via NAT Gateway)

- iv) DB Security Group
  - Inbound:
    - MySql (3306) from ASG-App Tier SG
  - Outbound:
    - Restricted / default outbond rules 




## 3. Compute & Load Balancing
- EC2 instances in private subnets
- Auto Scaling Group + Launch Template
- Application Load Balancer (ALB) in public subnets

---

## 4. Database Layer
- MySQL database 
- DB Security Group allowing traffic only from the App tier only

---

## 5. Storage
- S3 Bucket ReadOnlyAccess to all bucket contain and FullPermissions to specific directory 

---

## 6. Messaging & Notifications
- SNS Topic
- SQS Queue
- SNS ->SQS subscription
 
---

## 7. Monitoring
- CloudWatch Alarms
- CloudWatch Metrics
- Auto Scaling triggers

---

## Summary
This project demonstrates the creation of a complete small **3-tier infrastructure**, built entirely using AWS CLI commands.

---

## Components Created Using AWS CLI
- VPC, Subnets,SGs, Route Tables, IGW, NAT
- EC2, ALB, ASG
- S3 Bucket
- MySQL (EC2-hosted)
- SNS & SQS
- CloudWatch Alarms




## Debugging & Troubleshooting

This project involved extensive troubleshooting and validation during manual AWS CLI deployment, including:

- Understanding how dynamic IPs are assigned  by AWS to EC2 instance and managing SSH workflow 
- Configuring and resolving Bastion host jumping SSH access       
- Debugging IAM permission issues and malformed policies
- Identifying and fixing SNS → SQS delivery failures
- Correcting SQS access policy formats
- Debugging SecurityGroups intergartion and work-flow 
- Verifying CloudWatch alarm triggers using controlled CPU stress testing
- Diagnosing EC2 and Auto Scaling issues using Linux system tools
  (systemctl, journalctl, top, stress)
- Validating network connectivity across public and private subnets
- Resolving routing and security group misconfigurations
