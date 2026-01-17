# Emergency Stop Script - Stop ALL AWS Resources Immediately
# Use this if you see unexpected charges

Write-Host "========================================" -ForegroundColor Red
Write-Host "EMERGENCY AWS RESOURCE CLEANUP" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "⚠️  WARNING: This will stop/delete ALL resources!" -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "Are you sure? Type 'YES' to continue"

if ($confirm -ne "YES") {
    Write-Host "Cancelled." -ForegroundColor Green
    exit 0
}

$region = "us-east-1"

Write-Host ""
Write-Host "Starting emergency cleanup..." -ForegroundColor Red
Write-Host ""

# 1. Stop all ECS Services
Write-Host "1. Stopping ECS services..." -ForegroundColor Yellow
try {
    $clusters = aws ecs list-clusters --region $region --query 'clusterArns' --output json | ConvertFrom-Json
    foreach ($cluster in $clusters) {
        $clusterName = $cluster.Split('/')[-1]
        $services = aws ecs list-services --cluster $clusterName --region $region --query 'serviceArns' --output json | ConvertFrom-Json
        foreach ($service in $services) {
            $serviceName = $service.Split('/')[-1]
            Write-Host "   Stopping $serviceName..." -ForegroundColor Yellow
            aws ecs update-service --cluster $clusterName --service $serviceName --desired-count 0 --region $region 2>$null
            Start-Sleep -Seconds 2
            aws ecs delete-service --cluster $clusterName --service $serviceName --force --region $region 2>$null
        }
    }
    Write-Host "   ✓ ECS services stopped" -ForegroundColor Green
} catch {
    Write-Host "   ✓ No ECS services to stop" -ForegroundColor Green
}

# 2. Stop all EC2 Instances
Write-Host "2. Stopping EC2 instances..." -ForegroundColor Yellow
try {
    $instances = aws ec2 describe-instances --region $region --filters "Name=instance-state-name,Values=running" --query 'Reservations[*].Instances[*].InstanceId' --output text 2>$null
    if ($instances) {
        Write-Host "   Stopping instances: $instances" -ForegroundColor Yellow
        aws ec2 stop-instances --instance-ids $instances --region $region 2>$null
        Write-Host "   ✓ EC2 instances stopped" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No EC2 instances to stop" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No EC2 instances to stop" -ForegroundColor Green
}

# 3. Delete NAT Gateways
Write-Host "3. Deleting NAT Gateways..." -ForegroundColor Yellow
try {
    $natGateways = aws ec2 describe-nat-gateways --region $region --filter "Name=state,Values=available" --query 'NatGateways[*].NatGatewayId' --output text 2>$null
    if ($natGateways) {
        foreach ($nat in $natGateways.Split()) {
            Write-Host "   Deleting NAT Gateway: $nat" -ForegroundColor Yellow
            aws ec2 delete-nat-gateway --nat-gateway-id $nat --region $region 2>$null
        }
        Write-Host "   ✓ NAT Gateways deleted" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No NAT Gateways to delete" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No NAT Gateways to delete" -ForegroundColor Green
}

# 4. Delete Load Balancers
Write-Host "4. Deleting Load Balancers..." -ForegroundColor Yellow
try {
    $albs = aws elbv2 describe-load-balancers --region $region --query 'LoadBalancers[*].LoadBalancerArn' --output text 2>$null
    if ($albs) {
        foreach ($alb in $albs.Split()) {
            Write-Host "   Deleting ALB: $alb" -ForegroundColor Yellow
            aws elbv2 delete-load-balancer --load-balancer-arn $alb --region $region 2>$null
        }
        Write-Host "   ✓ Load Balancers deleted" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No Load Balancers to delete" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No Load Balancers to delete" -ForegroundColor Green
}

# 5. Delete RDS Instances
Write-Host "5. Deleting RDS instances..." -ForegroundColor Yellow
try {
    $rdsInstances = aws rds describe-db-instances --region $region --query 'DBInstances[*].DBInstanceIdentifier' --output text 2>$null
    if ($rdsInstances) {
        foreach ($rds in $rdsInstances.Split()) {
            Write-Host "   Deleting RDS: $rds" -ForegroundColor Yellow
            aws rds delete-db-instance --db-instance-identifier $rds --skip-final-snapshot --region $region 2>$null
        }
        Write-Host "   ✓ RDS instances deleted" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No RDS instances to delete" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No RDS instances to delete" -ForegroundColor Green
}

# 6. Delete EKS Clusters
Write-Host "6. Deleting EKS clusters..." -ForegroundColor Yellow
try {
    $eksClusters = aws eks list-clusters --region $region --query 'clusters' --output text 2>$null
    if ($eksClusters) {
        foreach ($eks in $eksClusters.Split()) {
            Write-Host "   Deleting EKS: $eks" -ForegroundColor Yellow
            # Note: EKS deletion is complex, recommend manual deletion
            Write-Host "   ⚠️  Please delete EKS cluster '$eks' manually from AWS Console" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ✓ No EKS clusters found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No EKS clusters found" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Emergency Cleanup Complete" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Run Terraform destroy to clean up remaining resources:" -ForegroundColor White
Write-Host "   cd terraform; terraform destroy" -ForegroundColor Yellow
Write-Host ""
Write-Host "2. Check AWS Console to verify all resources are deleted" -ForegroundColor White
Write-Host ""
Write-Host "3. Monitor your billing for next 24 hours" -ForegroundColor White
Write-Host "   AWS Console → Billing → Cost Explorer" -ForegroundColor Yellow
Write-Host ""
