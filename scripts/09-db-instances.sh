#!/bin/bash

set -euo pipefail 



set -a
source test.env 
set +a

DB_SUB_GRP=$(aws rds create-db-subnet-group --db-subnet-group-name CUS-DB-SUB-GRP --db-subnet-group-description "three-tier-db-subnet-group" --subnet-ids  "$DB1_SUB" "$DB2_SUB" --query "DBSubnetGroup.DBSubnetGroupName" --output text)
echo "DB_SUB_GRP=$DB_SUB_GRP" >> test.env

NAME=STRONG
PASS=Strong9090

echo "NAME=$NAME" >> test.env
echo "PASS=$PASS" >> test.env


DB_INST_ID=$(aws rds create-db-instance --db-instance-identifier cus-db --db-instance-class db.t3.micro --engine mysql --master-username "$NAME" --master-user-password "$PASS" --allocated-storage 20 --vpc-security-group-ids "$DB_SG" --db-subnet-group-name "$DB_SUB_GRP" --no-publicly-accessible  --query "DBInstance.DBInstanceIdentifier" --output text)

aws rds wait db-instance-available --db-instance-identifier "$DB_INST_ID"
echo "DB_INST_ID=$DB_INST_ID" >> test.env

DB_ENDPOINT_ADR=$(aws rds describe-db-instances   --db-instance-identifier "$DB_INST_ID"   --query "DBInstances[0].Endpoint.Address"   --output text)
echo "DB_ENDPOINT_ADR=$DB_ENDPOINT_ADR" >> test.env
