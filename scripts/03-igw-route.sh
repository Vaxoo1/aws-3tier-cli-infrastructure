#!/bin/bash
set -euo pipefail

set -a
source test.env


PUB_IGW_ID=$(aws ec2 create-internet-gateway --tag-specifications "ResourceType=internet-gateway,Tags=[{Key=Name,Value=custom-igw}]" --query "InternetGateway.InternetGatewayId" --output text)
echo "PUB_IGW_ID=$PUB_IGW_ID" >> test.env

aws ec2 attach-internet-gateway --internet-gateway-id $PUB_IGW_ID --vpc-id $VPC_ID

