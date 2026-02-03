#!/bin/bash

set -euo pipefail

set -a
source test.env
set +a

IMAGE_ID=$(aws ec2 describe-images --owners amazon --filters "Name=name,Values=al2023-ami-*-x86_64" --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)
echo "IMAGE_ID=$IMAGE_ID" >> test.env


ROLE_NAME=AppSrvEC2Role
INST_PRO=AppEC2Profile



echo "ROLE_NAME=$ROLE_NAME" >> test.env
echo "INST_PRO=$INST_PRO" >> test.env


aws iam create-role --role-name "$ROLE_NAME" --assume-role-policy-document '{
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Principal": {
          "Service": "ec2.amazonaws.com"
        },
        "Action": "sts:AssumeRole"
      }
    ]
  }'

aws iam attach-role-policy --role-name "$ROLE_NAME" --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
aws iam create-instance-profile  --instance-profile-name  "$INST_PRO"

aws iam add-role-to-instance-profile --instance-profile-name "$INST_PRO" --role-name "$ROLE_NAME"

ROLE_ARN=$(aws iam get-role --role-name "$ROLE_NAME" --query "Role.Arn" --output text)
echo "ROLE_ARN=$ROLE_ARN" >> test.env

LAU_TEM_ID=$(aws ec2 create-launch-template --launch-template-name APPTEMPLATE --launch-template-data "$(
cat <<EOF
{
"ImageId":"$IMAGE_ID",
"InstanceType":"t3.micro",
"KeyName":"vod-key",
"SecurityGroupIds":["$APP_SG"],
"IamInstanceProfile":{
"Name":"$INST_PRO"
}
}
EOF
)" --query "LaunchTemplate.LaunchTemplateId" --output text)


echo "LAU_TEM_ID=$LAU_TEM_ID" >> test.env

ASGN=APPASG
echo "ASGN=$ASGN" >> test.env

aws autoscaling create-auto-scaling-group --auto-scaling-group-name "$ASGN" --launch-template LaunchTemplateName=APPTEMPLATE,Version=1 --vpc-zone-identifier "$APP1_SUB, $APP2_SUB" --min-size 2 --max-size 4 --desired-capacity 2 --target-group-arns "$TG_ARN" --health-check-type ELB --health-check-grace-period 300

aws autoscaling put-scaling-policy --auto-scaling-group-name "$ASGN" --policy-name CPUScaleOut --policy-type TargetTrackingScaling --target-tracking-configuration '{
"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},
"TargetValue":70.0
}'


