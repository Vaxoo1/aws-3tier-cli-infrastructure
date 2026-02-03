#!/bin/bash

set -euo pipefail


set -a
source test.env
set +a


PUB_RT=$(aws ec2 create-route-table --tag-specifications "ResourceType=route-table,Tags=[{Key=Name,Value=public-rt}]" --vpc-id $VPC_ID --query "RouteTable.RouteTableId" --output text)
echo "PUB_RT=$PUB_RT" >> test.env


aws ec2 associate-route-table --route-table-id $PUB_RT --subnet-id $BAS1_SUB
aws ec2 associate-route-table --route-table-id $PUB_RT --subnet-id $LB2_SUB


PUB_ASSOC1_ID=$(aws ec2 describe-route-tables --route-table-id $PUB_RT --query "RouteTables[].Associations[0].RouteTableAssociationId" --output text)
echo "PUB_ASSOC_1_ID=$PUB_ASSOC1_ID" >> test.env

PUB_ASSOC2_ID=$(aws ec2 describe-route-tables --route-table-id $PUB_RT --query "RouteTables[].Associations[1].RouteTableAssociationId" --output text)
echo "PUB_ASSOC_2_ID=$PUB_ASSOC2_ID" >> test.env

aws ec2 create-route --route-table-id $PUB_RT --destination-cidr-block 0.0.0.0/0 --gateway-id $PUB_IGW_ID


APP_RT=$(aws ec2 create-route-table --tag-specifications "ResourceType=route-table,Tags=[{Key=Name,Value=app-rt}]" --vpc-id $VPC_ID --query "RouteTable.RouteTableId" --output text)
echo "APP_RT=$APP_RT" >> test.env

aws ec2 associate-route-table --route-table-id $APP_RT --subnet-id $APP1_SUB
aws ec2 associate-route-table --route-table-id $APP_RT --subnet-id $APP2_SUB

APP_ASSOC1_ID=$(aws ec2 describe-route-tables --route-table-id $APP_RT --query "RouteTables[].Associations[0].RouteTableAssociationId" --output text)
echo "APP_ASSOC_1_ID=$APP_ASSOC1_ID" >> test.env

APP_ASSOC2_ID=$(aws ec2 describe-route-tables --route-table-id $APP_RT --query "RouteTables[].Associations[1].RouteTableAssociationId" --output text)
echo "APP_ASSOC_2_ID=$APP_ASSOC2_ID" >> test.env






DB_RT=$(aws ec2 create-route-table --vpc-id $VPC_ID --tag-specifications "ResourceType=route-table,Tags=[{Key=Name,Value=db-rt}]" --query "RouteTable.RouteTableId" --output text)
echo "DB_RT=$DB_RT" >> test.env
aws ec2 associate-route-table --route-table $DB_RT --subnet-id $DB1_SUB
aws ec2 associate-route-table --route-table $DB_RT --subnet-id $DB2_SUB

DB_ASSOC1_ID=$(aws ec2 describe-route-tables --route-table-id $DB_RT --query "RouteTables[].Associations[0].RouteTableAssociationId" --output text)
echo "DB_ASSOC_1_ID=$DB_ASSOC1_ID" >> test.env

DB_ASSOC2_ID=$(aws ec2 describe-route-tables --route-table-id $DB_RT --query "RouteTables[].Associations[1].RouteTableAssociationId" --output text)
echo "DB_ASSOC_2_ID=$DB_ASSOC2_ID" >> test.env
 
