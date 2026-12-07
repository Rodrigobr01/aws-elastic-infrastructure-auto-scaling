#!/usr/bin/env bash
set -euo pipefail
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-west-2}"
ASG_NAME="${ASG_NAME:-WebServerASG}"
: "${TG_ARN:?Defina TG_ARN}"
: "${ALB_DNS:?Defina ALB_DNS}"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --query 'AutoScalingGroups[*].[AutoScalingGroupName,MinSize,MaxSize,DesiredCapacity]' --output table
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --query 'AutoScalingGroups[0].Instances[*].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]' --output table
aws elbv2 describe-target-health --target-group-arn "$TG_ARN" --query 'TargetHealthDescriptions[*].[Target.Id,Target.Port,TargetHealth.State]' --output table
aws autoscaling describe-scaling-activities --auto-scaling-group-name "$ASG_NAME" --max-items 10 --query 'Activities[*].[StartTime,Description,StatusCode,Cause]' --output table
curl --fail --max-time 20 -I "http://$ALB_DNS/index.php"
