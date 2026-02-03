#!/bin/bash

set -euo pipefail

set -a
source test.env
set +a


EIP_ALLOC_ID=$(aws ec2 allocate-address --domain vpc --query "AllocationId" --output text)
echo "EIP_ALLOC_ID=$EIP_ALLOC_ID" >> test.env

NAT_ID=$(aws ec2 create-nat-gateway --subnet-id $LB2_SUB --allocation-id $EIP_ALLOC_ID --tag-specifications "ResourceType=natgateway,Tags=[{Key=Name,Value=CUS_NAT}]" --query "NatGateway.NatGatewayId" --output text)
aws ec2 wait nat-gateway-available --nat-gateway-ids $NAT_ID

echo "NAT_ID=$NAT_ID" >> test.env


aws ec2 create-route --route-table-id $APP_RT --destination-cidr-block 0.0.0.0/0 --nat-gateway-id $NAT_ID

