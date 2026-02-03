#!/bin/bash

set -euo pipefail

set -a
source test.env
set +a


BAS_SG=$(aws ec2 create-security-group --group-name bastion-sg --description "BASTION_SECURITY_GROUP" --vpc-id $VPC_ID --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=bastion-sg}]" --query "GroupId" --output text)
echo "BAS_SG=$BAS_SG" >> test.env

MY_IP=$(curl -4 -s https://checkip.amazonaws.com)/32
echo "MY_IP=$MY_IP" >> test.env
aws ec2 authorize-security-group-ingress --group-id $BAS_SG --protocol tcp --port 22 --cidr $MY_IP


LB_SG=$(aws ec2 create-security-group --group-name public-sg --description "LOAD-BALANCER__SECURITY_GROUP" --vpc-id $VPC_ID --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=public-sg}]" --query "GroupId" --output text)
echo "LB_SG=$LB_SG" >> test.env

aws ec2 authorize-security-group-ingress --group-id $LB_SG --protocol tcp --port 80 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id $LB_SG --protocol tcp --port 443 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id $LB_SG --protocol tcp --port 22 --source-group $BAS_SG

APP_SG=$(aws ec2 create-security-group --group-name app-sg --description "APP_SERVER_SECURITY_GROUP" --vpc-id $VPC_ID --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=app-sg}]" --query "GroupId" --output text)
echo "APP_SG=$APP_SG" >> test.env

aws ec2 authorize-security-group-ingress --group-id $APP_SG --protocol tcp --port 80 --source-group $LB_SG
aws ec2 authorize-security-group-ingress --group-id $APP_SG --protocol tcp --port 22 --source-group $BAS_SG

DB_SG=$(aws ec2 create-security-group --group-name db-sg --description "DB_SERVER_SECURITY_GROUP" --vpc-id $VPC_ID --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=db-sg}]" --query "GroupId" --output text)
echo "DB_SG=$DB_SG" >> test.env
aws ec2 authorize-security-group-ingress --group-id $DB_SG --protocol tcp --port 3306 --source-group $APP_SG




