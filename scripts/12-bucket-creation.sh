#!/bin/bash

set -euo pipefail

set -a
source test.env
set +a

BKT_NAME=marshall-bucket-1010
REGION=ap-south-1

echo "BKT_NAME=$BKT_NAME" >> test.env
echo "REGION=$REGION" >> test.env
echo "$ROLE_ARN"
echo "------------------ Creating Bucket ----------------"

aws s3api create-bucket --bucket "$BKT_NAME" --region "$REGION" --create-bucket-configuration LocationConstraint=$REGION




aws s3api put-bucket-policy --bucket "$BKT_NAME" --policy "$(cat << EOF
{
"Version":"2012-10-17",
"Statement":[
{
"Sid":"AllowOnlyBasEC2RoleFullAccess",
"Effect":"Allow",
"Principal":{
"AWS":"$ROLE_ARN"
},
"Action":"s3:*",
"Resource":[
"arn:aws:s3:::$BKT_NAME",
"arn:aws:s3:::$BKT_NAME/*"
]
}
]
}
EOF
)"



