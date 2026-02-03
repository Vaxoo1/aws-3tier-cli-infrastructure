#!/bin/bash
set -euo pipefail


VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/21 --region ap-south-1 --tag-specifications "ResourceType=vpc,Tags=[{Key=Name,Value=Marshall}]" --query "Vpc.VpcId" --output text)
 
echo "VPC_ID=$VPC_ID" >> test.env
 

aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames
aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-support

 
