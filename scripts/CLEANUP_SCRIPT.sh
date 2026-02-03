#!/bin/bash

set -euo pipefail

set -a
source test.env
set +a

echo "--------------- Updating Autoscaling group ---------------"

aws autoscaling update-auto-scaling-group --auto-scaling-group-name "$ASGN" --min-size 0 --desired-capacity 0 --max-size 0

echo "---------------- Deleting Instance ---------------"

aws ec2 stop-instances --instance-id $BAS_EC2_ID
aws ec2 terminate-instances --instance-id $BAS_EC2_ID

aws ec2 wait instance-terminated --instance-ids "$BAS_EC2_ID"



echo "---------Deleting DB-Instances---------"

aws rds delete-db-instance --db-instance-identifier $DB_INST_ID --skip-final-snapshot
aws rds wait db-instance-deleted --db-instance-identifier "$DB_INST_ID"
aws rds delete-db-subnet-group --db-subnet-group-name $DB_SUB_GRP






echo "----------Deleting Nat gateway and releasing Elastic IP Address--------"

aws ec2 delete-nat-gateway --nat-gateway-id $NAT_ID
aws ec2 wait nat-gateway-deleted --nat-gateway-ids "$NAT_ID"
aws ec2 release-address --allocation-id $EIP_ALLOC_ID


echo "---------Deleting LaunchTemplate Id------------"
aws ec2 delete-launch-template --launch-template-id $LAU_TEM_ID


echo "-----------Deleting Listener,Load-Balancer, and Target Groups---------"

aws elbv2 delete-listener --listener-arn $LIS_ARN
aws elbv2 delete-load-balancer --load-balancer-arn $LB_ARN

aws elbv2 wait load-balancers-deleted --load-balancer-arns "$LB_ARN"

aws elbv2 delete-target-group --target-group-arn $TG_ARN


echo "------------Disassociating Subnets and deleting Route-Table------------"

aws ec2 disassociate-route-table --association-id $PUB_ASSOC_1_ID
aws ec2 disassociate-route-table --association-id $PUB_ASSOC_2_ID
aws ec2 delete-route-table --route-table-id $PUB_RT


aws ec2 disassociate-route-table --association-id $APP_ASSOC_1_ID
aws ec2 disassociate-route-table --association-id $APP_ASSOC_2_ID
aws ec2 delete-route-table --route-table-id $APP_RT


aws ec2 disassociate-route-table --association-id $DB_ASSOC_1_ID
aws ec2 disassociate-route-table --association-id $DB_ASSOC_2_ID
aws ec2 delete-route-table --route-table-id $DB_RT


echo "-----------Revoking ingress rules -----------"

aws ec2 revoke-security-group-ingress --group-id "$BAS_SG" --ip-permissions "$(aws ec2 describe-security-groups --group-id "$BAS_SG" --query 'SecurityGroups[0].IpPermissions' --output json)"
aws ec2 revoke-security-group-ingress --group-id "$LB_SG" --ip-permissions "$(aws ec2 describe-security-groups --group-id "$LB_SG" --query 'SecurityGroups[0].IpPermissions' --output json)"
aws ec2 revoke-security-group-ingress --group-id "$APP_SG" --ip-permissions "$(aws ec2 describe-security-groups --group-id "$APP_SG" --query 'SecurityGroups[0].IpPermissions' --output json)"
aws ec2 revoke-security-group-ingress --group-id "$DB_SG" --ip-permissions "$(aws ec2 describe-security-groups --group-id "$DB_SG" --query 'SecurityGroups[0].IpPermissions' --output json)"


echo "-----------deleting AutoScalingGroup---------"
aws autoscaling delete-auto-scaling-group --auto-scaling-group-name "$ASGN"


echo "------------Deleting Security-Groups---------" 

aws ec2 delete-security-group --group-id "$BAS_SG"
aws ec2 delete-security-group --group-id "$LB_SG"
aws ec2 delete-security-group --group-id "$APP_SG"
aws ec2 delete-security-group --group-id "$DB_SG"



echo "----------Deleting subnets---------"


aws ec2 delete-subnet --subnet-id "$BAS1_SUB"
aws ec2 delete-subnet --subnet-id "$LB2_SUB"
aws ec2 delete-subnet --subnet-id "$APP1_SUB"
aws ec2 delete-subnet --subnet-id "$APP2_SUB"
aws ec2 delete-subnet --subnet-id "$DB1_SUB"
aws ec2 delete-subnet --subnet-id "$DB2_SUB"


echo "------------Detaching IGW from VPC and deleting IGW-------------"

aws ec2 detach-internet-gateway --internet-gateway-id "$PUB_IGW_ID" --vpc-id "$VPC_ID"
aws ec2 delete-internet-gateway --internet-gateway-id "$PUB_IGW_ID"


echo "-----------Removing instance profile and detaching Policies from role--------------"

aws iam remove-role-from-instance-profile  --instance-profile-name "$INST_PRO" --role-name "$ROLE_NAME"
aws iam delete-instance-profile --instance-profile-name "$INST_PRO"

POLICY_ARN=$(aws iam list-attached-role-policies --role-name "$ROLE_NAME" --query "AttachedPolicies[].PolicyArn" --output text)
aws iam detach-role-policy --role-name "$ROLE_NAME" --policy-arn "$POLICY_ARN"

aws iam delete-role --role-name "$ROLE_NAME"



echo "------------Deleting SNS, SQS and cloudwatch alarm-----------"

aws sns unsubscribe --subscription-arn $SRP_ARN
aws sns delete-topic --topic-arn  $TOPIC_ARN
aws sqs delete-queue --queue-url $QUE_URL
aws cloudwatch delete-alarms --alarm-name $ALARM






echo "----------Deleting Bucket ---------"
aws s3 rm "s3://$BKT_NAME" --recursive
aws s3api delete-bucket --bucket "$BKT_NAME" --region "$REGION"



echo "---------Lastly deleting VPC---------"

aws ec2 delete-vpc --vpc-id $VPC_ID



rm -f test.env

