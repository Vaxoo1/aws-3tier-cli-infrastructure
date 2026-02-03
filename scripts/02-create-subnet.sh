#!/bin/bash 
set -euo pipefail

set -a
source test.env
set +a



BAS1_SUB=$(aws ec2 create-subnet --cidr-block 10.0.0.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1a --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=bastion-subnet}]" --query "Subnet.SubnetId" --output text)

echo "BAS1_SUB=$BAS1_SUB" >> test.env

LB2_SUB=$(aws ec2 create-subnet --cidr-block 10.0.1.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1b  --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=LB2-subnet}]" --query "Subnet.SubnetId" --output text)
echo "LB2_SUB=$LB2_SUB" >> test.env

APP1_SUB=$(aws ec2 create-subnet --cidr-block 10.0.2.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1a --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=app1-subnet}]" --query "Subnet.SubnetId" --output text)
echo "APP1_SUB=$APP1_SUB" >> test.env

APP2_SUB=$(aws ec2 create-subnet --cidr-block 10.0.3.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1b  --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=app2-subnet}]" --query "Subnet.SubnetId" --output text)
echo "APP2_SUB=$APP2_SUB" >> test.env


DB1_SUB=$(aws ec2 create-subnet --cidr-block 10.0.4.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1a  --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=db1-subnet}]" --query "Subnet.SubnetId" --output text)
echo "DB1_SUB=$DB1_SUB" >> test.env

DB2_SUB=$(aws ec2 create-subnet --cidr-block 10.0.5.0/24 --vpc-id $VPC_ID --availability-zone ap-south-1b  --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=db2-subnet}]" --query "Subnet.SubnetId" --output text)
echo "DB2_SUB=$DB2_SUB" >> test.env




