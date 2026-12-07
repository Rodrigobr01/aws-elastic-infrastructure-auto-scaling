#!/usr/bin/env bash
set -euo pipefail
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-west-2}"
ASG_NAME="${ASG_NAME:-WebServerASG}"
aws cloudwatch describe-alarms --alarm-name-prefix "TargetTracking-$ASG_NAME-" --query 'MetricAlarms[*].[MetricName,Period,EvaluationPeriods,Threshold,StateValue,StateReason]' --output table
aws cloudwatch get-metric-statistics --namespace AWS/EC2 --metric-name CPUUtilization --dimensions "Name=AutoScalingGroupName,Value=$ASG_NAME" --start-time "$(date -u -d '30 minutes ago' +%Y-%m-%dT%H:%M:%SZ)" --end-time "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --period "${PERIOD:-300}" --statistics Average Maximum Minimum --query 'sort_by(Datapoints,&Timestamp)[*].[Timestamp,Average,Maximum,Minimum]' --output table
