#!/bin/bash
set -euo pipefail

set -a 
source test.env
set +a


QUE_URL=$(aws sqs create-queue --queue-name APP-QUEUE --query "QueueUrl" --output text)
echo "QUE_URL=$QUE_URL" >> test.env

QUE_ARN=$(aws sqs get-queue-attributes --queue-url $QUE_URL --attribute-names QueueArn --query "Attributes.QueueArn" --output text)
echo "QUE_ARN=$QUE_ARN" >> test.env


TOPIC_ARN=$(aws sns create-topic --name APP-SNS --query "TopicArn" --output text)
echo "TOPIC_ARN=$TOPIC_ARN" >> test.env

SRP_ARN=$(aws sns subscribe --topic-arn $TOPIC_ARN --protocol sqs --notification-endpoint $QUE_ARN --query "SubscriptionArn" --output text)
echo "SRP_ARN=$SRP_ARN" >> test.env

ALARM=cus-app-alarm
echo "ALARM=$ALARM" >> test.env

aws cloudwatch put-metric-alarm --alarm-name $ALARM --metric-name CPUUtilization --namespace AWS/EC2 --statistic Average --period 300 --threshold 70 --comparison-operator GreaterThanThreshold --dimensions Name=AutoScalingGroupName,Value=APPASG --evaluation-periods 1 --alarm-actions $TOPIC_ARN --ok-actions $TOPIC_ARN --treat-missing-data notBreaching --unit Percent 

CLD_ALARM=$(aws cloudwatch describe-alarms --alarm-names $ALARM --query "MetricAlarms[0].AlarmName" --output text
)
echo "CLD_ALARM=$CLD_ALARM" >> test.env


