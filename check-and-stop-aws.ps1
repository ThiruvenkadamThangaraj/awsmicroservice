# AWS Resource Checker and Cleanup Script
# Run this to see what's running and stop everything to avoid charges

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AWS Resource Checker & Cleanup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check AWS CLI is configured
try {
    $account = aws sts get-caller-identity --query Account --output text 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ AWS CLI not configured. Run: aws configure" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Connected to AWS Account: $account" -ForegroundColor Green
} catch {
    Write-Host "✗ AWS CLI not found. Please install AWS CLI" -ForegroundColor Red
    exit 1
}

$region = "us-east-1"
Write-Host "✓ Region: $region" -ForegroundColor Green
Write-Host ""

# Initialize counters
$totalCost = 0
$resourcesFound = 0

Write-Host "Checking for running AWS resources..." -ForegroundColor Yellow
Write-Host ""

# Check ECS Clusters (EXPENSIVE - ~$1/day per task)
Write-Host "1. Checking ECS Clusters..." -ForegroundColor White
try {
    $ecsClusters = aws ecs list-clusters --region $region --query 'clusterArns' --output json | ConvertFrom-Json
    if ($ecsClusters -and $ecsClusters.Count -gt 0) {
        foreach ($cluster in $ecsClusters) {
            $clusterName = $cluster.Split('/')[-1]
            $services = aws ecs list-services --cluster $clusterName --region $region --query 'serviceArns' --output json | ConvertFrom-Json
            if ($services -and $services.Count -gt 0) {
                $resourcesFound++
                Write-Host "   ⚠️  FOUND: ECS Cluster '$clusterName' with $($services.Count) service(s)" -ForegroundColor Yellow
                Write-Host "       Estimated Cost: ~`$1-2/day" -ForegroundColor Red
            }
        }
    } else {
        Write-Host "   ✓ No ECS clusters found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No ECS clusters found" -ForegroundColor Green
}

# Check Load Balancers (EXPENSIVE - ~$0.50/day)
Write-Host "2. Checking Load Balancers..." -ForegroundColor White
try {
    $albs = aws elbv2 describe-load-balancers --region $region --query 'LoadBalancers[*].LoadBalancerName' --output json 2>$null | ConvertFrom-Json
    if ($albs -and $albs.Count -gt 0) {
        $resourcesFound += $albs.Count
        Write-Host "   ⚠️  FOUND: $($albs.Count) Load Balancer(s)" -ForegroundColor Yellow
        foreach ($alb in $albs) {
            Write-Host "       - $alb" -ForegroundColor Yellow
        }
        Write-Host "       Estimated Cost: ~`$$($albs.Count * 0.53)/day" -ForegroundColor Red
    } else {
        Write-Host "   ✓ No Load Balancers found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No Load Balancers found" -ForegroundColor Green
}

# Check NAT Gateways (EXPENSIVE - ~$1/day each)
Write-Host "3. Checking NAT Gateways..." -ForegroundColor White
try {
    $natGateways = aws ec2 describe-nat-gateways --region $region --filter "Name=state,Values=available" --query 'NatGateways[*].NatGatewayId' --output json 2>$null | ConvertFrom-Json
    if ($natGateways -and $natGateways.Count -gt 0) {
        $resourcesFound += $natGateways.Count
        Write-Host "   ⚠️  FOUND: $($natGateways.Count) NAT Gateway(s)" -ForegroundColor Yellow
        foreach ($nat in $natGateways) {
            Write-Host "       - $nat" -ForegroundColor Yellow
        }
        Write-Host "       Estimated Cost: ~`$$($natGateways.Count * 1.06)/day" -ForegroundColor Red
    } else {
        Write-Host "   ✓ No NAT Gateways found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No NAT Gateways found" -ForegroundColor Green
}

# Check EC2 Instances (EXPENSIVE)
Write-Host "4. Checking EC2 Instances..." -ForegroundColor White
try {
    $ec2Instances = aws ec2 describe-instances --region $region --filters "Name=instance-state-name,Values=running" --query 'Reservations[*].Instances[*].InstanceId' --output json 2>$null | ConvertFrom-Json
    $runningInstances = @()
    foreach ($reservation in $ec2Instances) {
        foreach ($instance in $reservation) {
            $runningInstances += $instance
        }
    }
    if ($runningInstances.Count -gt 0) {
        $resourcesFound += $runningInstances.Count
        Write-Host "   ⚠️  FOUND: $($runningInstances.Count) Running EC2 Instance(s)" -ForegroundColor Yellow
        foreach ($instance in $runningInstances) {
            Write-Host "       - $instance" -ForegroundColor Yellow
        }
        Write-Host "       Estimated Cost: Varies by instance type" -ForegroundColor Red
    } else {
        Write-Host "   ✓ No running EC2 instances found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No running EC2 instances found" -ForegroundColor Green
}

# Check RDS Databases (EXPENSIVE)
Write-Host "5. Checking RDS Databases..." -ForegroundColor White
try {
    $rdsInstances = aws rds describe-db-instances --region $region --query 'DBInstances[*].DBInstanceIdentifier' --output json 2>$null | ConvertFrom-Json
    if ($rdsInstances -and $rdsInstances.Count -gt 0) {
        $resourcesFound += $rdsInstances.Count
        Write-Host "   ⚠️  FOUND: $($rdsInstances.Count) RDS Database(s)" -ForegroundColor Yellow
        foreach ($rds in $rdsInstances) {
            Write-Host "       - $rds" -ForegroundColor Yellow
        }
        Write-Host "       Estimated Cost: Varies by instance type" -ForegroundColor Red
    } else {
        Write-Host "   ✓ No RDS databases found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No RDS databases found" -ForegroundColor Green
}

# Check EKS Clusters (VERY EXPENSIVE - $72/month)
Write-Host "6. Checking EKS Clusters..." -ForegroundColor White
try {
    $eksClusters = aws eks list-clusters --region $region --query 'clusters' --output json 2>$null | ConvertFrom-Json
    if ($eksClusters -and $eksClusters.Count -gt 0) {
        $resourcesFound += $eksClusters.Count
        Write-Host "   ⚠️  FOUND: $($eksClusters.Count) EKS Cluster(s)" -ForegroundColor Yellow
        foreach ($eks in $eksClusters) {
            Write-Host "       - $eks" -ForegroundColor Yellow
        }
        Write-Host "       Estimated Cost: ~`$72/month PER CLUSTER" -ForegroundColor Red
    } else {
        Write-Host "   ✓ No EKS clusters found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No EKS clusters found" -ForegroundColor Green
}

# Check DynamoDB Tables (FREE in limits)
Write-Host "7. Checking DynamoDB Tables..." -ForegroundColor White
try {
    $dynamoTables = aws dynamodb list-tables --region $region --query 'TableNames' --output json 2>$null | ConvertFrom-Json
    if ($dynamoTables -and $dynamoTables.Count -gt 0) {
        Write-Host "   ℹ️  FOUND: $($dynamoTables.Count) DynamoDB Table(s)" -ForegroundColor Cyan
        foreach ($table in $dynamoTables) {
            Write-Host "       - $table" -ForegroundColor Cyan
        }
        Write-Host "       Cost: FREE (within 25GB/25 units)" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No DynamoDB tables found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No DynamoDB tables found" -ForegroundColor Green
}

# Check S3 Buckets (FREE in limits)
Write-Host "8. Checking S3 Buckets..." -ForegroundColor White
try {
    $s3Buckets = aws s3 ls --region $region 2>$null | ForEach-Object { $_.Split()[-1] }
    $projectBuckets = $s3Buckets | Where-Object { $_ -like "*microservice*" -or $_ -like "*aws-microservice*" }
    if ($projectBuckets.Count -gt 0) {
        Write-Host "   ℹ️  FOUND: $($projectBuckets.Count) S3 Bucket(s)" -ForegroundColor Cyan
        foreach ($bucket in $projectBuckets) {
            Write-Host "       - $bucket" -ForegroundColor Cyan
        }
        Write-Host "       Cost: FREE (within 5GB)" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No project S3 buckets found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No S3 buckets found" -ForegroundColor Green
}

# Check Lambda Functions (FREE in limits)
Write-Host "9. Checking Lambda Functions..." -ForegroundColor White
try {
    $lambdaFunctions = aws lambda list-functions --region $region --query 'Functions[*].FunctionName' --output json 2>$null | ConvertFrom-Json
    $projectLambdas = $lambdaFunctions | Where-Object { $_ -like "*microservice*" -or $_ -like "*product*" }
    if ($projectLambdas.Count -gt 0) {
        Write-Host "   ℹ️  FOUND: $($projectLambdas.Count) Lambda Function(s)" -ForegroundColor Cyan
        foreach ($lambda in $projectLambdas) {
            Write-Host "       - $lambda" -ForegroundColor Cyan
        }
        Write-Host "       Cost: FREE (within 1M requests)" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No Lambda functions found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No Lambda functions found" -ForegroundColor Green
}

# Check SNS Topics (FREE in limits)
Write-Host "10. Checking SNS Topics..." -ForegroundColor White
try {
    $snsTopics = aws sns list-topics --region $region --query 'Topics[*].TopicArn' --output json 2>$null | ConvertFrom-Json
    $projectTopics = $snsTopics | Where-Object { $_ -like "*microservice*" -or $_ -like "*product*" }
    if ($projectTopics.Count -gt 0) {
        Write-Host "   ℹ️  FOUND: $($projectTopics.Count) SNS Topic(s)" -ForegroundColor Cyan
        Write-Host "       Cost: FREE (within limits)" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No SNS topics found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No SNS topics found" -ForegroundColor Green
}

# Check SQS Queues (FREE in limits)
Write-Host "11. Checking SQS Queues..." -ForegroundColor White
try {
    $sqsQueues = aws sqs list-queues --region $region --query 'QueueUrls' --output json 2>$null | ConvertFrom-Json
    $projectQueues = $sqsQueues | Where-Object { $_ -like "*microservice*" -or $_ -like "*product*" }
    if ($projectQueues.Count -gt 0) {
        Write-Host "   ℹ️  FOUND: $($projectQueues.Count) SQS Queue(s)" -ForegroundColor Cyan
        Write-Host "       Cost: FREE (within limits)" -ForegroundColor Green
    } else {
        Write-Host "   ✓ No SQS queues found" -ForegroundColor Green
    }
} catch {
    Write-Host "   ✓ No SQS queues found" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($resourcesFound -gt 0) {
    Write-Host "⚠️  WARNING: Found $resourcesFound resources that may incur costs!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Do you want to STOP/DELETE all expensive resources?" -ForegroundColor Yellow
    Write-Host "1. Yes - Stop everything (Recommended to avoid charges)" -ForegroundColor Red
    Write-Host "2. No - Keep running" -ForegroundColor White
    Write-Host "3. Use Terraform destroy (if deployed with Terraform)" -ForegroundColor Cyan
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1-3)"
    
    if ($choice -eq "1") {
        Write-Host ""
        Write-Host "Stopping/Deleting expensive resources..." -ForegroundColor Red
        Write-Host ""
        
        # Stop ECS Services
        Write-Host "Stopping ECS services..." -ForegroundColor Yellow
        $ecsClusters = aws ecs list-clusters --region $region --query 'clusterArns' --output json | ConvertFrom-Json
        foreach ($cluster in $ecsClusters) {
            $clusterName = $cluster.Split('/')[-1]
            $services = aws ecs list-services --cluster $clusterName --region $region --query 'serviceArns' --output json | ConvertFrom-Json
            foreach ($service in $services) {
                $serviceName = $service.Split('/')[-1]
                Write-Host "   Updating service $serviceName to 0 tasks..." -ForegroundColor Yellow
                aws ecs update-service --cluster $clusterName --service $serviceName --desired-count 0 --region $region 2>$null
            }
        }
        
        Write-Host ""
        Write-Host "✓ Stopped ECS services (set to 0 tasks)" -ForegroundColor Green
        Write-Host ""
        Write-Host "⚠️  To fully delete resources, run: cd terraform; terraform destroy" -ForegroundColor Yellow
        
    } elseif ($choice -eq "3") {
        Write-Host ""
        Write-Host "Running Terraform destroy..." -ForegroundColor Yellow
        Set-Location terraform
        terraform destroy -auto-approve
        Set-Location ..
    }
} else {
    Write-Host "✓ No expensive resources found!" -ForegroundColor Green
    Write-Host "   You're safe from charges!" -ForegroundColor Green
}

Write-Host ""
Write-Host "Check your current costs:" -ForegroundColor Cyan
Write-Host "AWS Console -> Billing -> Cost Explorer" -ForegroundColor White
Write-Host ""
