#!/bin/bash
set -euo pipefail 

set -a
source test.env
set +a



AMI_ID=$(aws ec2 describe-images --owners amazon --filters "Name=name,Values=al2023-ami-*-x86_64" --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)

BAS_EC2_ID=$(aws ec2 run-instances --image-id "$AMI_ID" --count 1 --instance-type t3.micro --key-name vod-key --security-group-ids "$BAS_SG" --subnet-id "$BAS1_SUB" --associate-public-ip-address --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=Bastion-EC2}]" --query "Instances[0].InstanceId" --output text)
echo "BAS_EC2_ID=$BAS_EC2_ID" >> test.env

aws  ec2 wait instance-running --instance-id "$BAS_EC2_ID" 

EC2_PUB_IP=$(aws ec2 describe-instances --instance-id "$BAS_EC2_ID" --query "Reservations[0].Instances[0].PublicIpAddress" --output text)
echo  "EC2_PUB_IP=$EC2_PUB_IP" >> test.env

 
