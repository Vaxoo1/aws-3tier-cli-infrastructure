#!/bin/bash
set -euo pipefail 

set -a
source test.env
set +a


TG_ARN=$(aws elbv2 create-target-group --name cus-app-tg --protocol HTTP --port 80 --vpc-id $VPC_ID --target-type instance --health-check-protocol HTTP --health-check-path /health --health-check-interval-seconds 30 --health-check-timeout-seconds 5 --healthy-threshold-count 2 --unhealthy-threshold-count 2 --matcher HttpCode=200 --query "TargetGroups[0].TargetGroupArn" --output text)
echo "TG_ARN=$TG_ARN" >> test.env


LB_ARN=$(aws elbv2 create-load-balancer --name cus-lb --subnets "$BAS1_SUB" "$LB2_SUB" --security-groups $LB_SG --scheme internet-facing --query "LoadBalancers[0].LoadBalancerArn" --output text)
echo "LB_ARN=$LB_ARN" >> test.env

aws elbv2 wait load-balancer-available --load-balancer-arn "$LB_ARN"

LIS_ARN=$(aws elbv2 create-listener --load-balancer-arn $LB_ARN --protocol HTTP --port 80 --default-actions Type=forward,TargetGroupArn=$TG_ARN --query "Listeners[0].ListenerArn" --output text)
echo "LIS_ARN=$LIS_ARN" >> test.env




