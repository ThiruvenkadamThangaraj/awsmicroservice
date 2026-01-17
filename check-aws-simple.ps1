# Simple AWS Resource Checker
# Check what's running in your AWS account

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AWS Resource Checker" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$region = "us-east-1"

# Test AWS CLI
Write-Host "Testing AWS connection..." -ForegroundColor Yellow
try {
    $account = aws sts get-caller-identity --query Account --output text 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Connected to AWS Account: $account" -ForegroundColor Green
        Write-Host "Region: $region" -ForegroundColor Green
    } else {
        Write-Host "ERROR: AWS CLI not configured" -ForegroundColor Red
        Write-Host "Run: aws configure" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "ERROR: AWS CLI not found" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Checking resources..." -ForegroundColor Yellow
Write-Host ""

# Check ECS Clusters
Write-Host "1. ECS Clusters:" -ForegroundColor White
$ecsClusters = aws ecs list-clusters --region $region 2>&1
if ($ecsClusters -like "*ClusterNotFoundException*" -or $ecsClusters -like "*clusterArns*: []") {
    Write-Host "   No ECS clusters found" -ForegroundColor Green
} else {
    Write-Host "   $ecsClusters" -ForegroundColor Yellow
}

# Check Load Balancers
Write-Host "2. Load Balancers:" -ForegroundColor White
$albs = aws elbv2 describe-load-balancers --region $region 2>&1
if ($albs -like "*LoadBalancerNotFoundException*" -or $albs -like "*LoadBalancers*: []") {
    Write-Host "   No Load Balancers found" -ForegroundColor Green
} else {
    Write-Host "   Found Load Balancers - Cost: ~$0.53/day each" -ForegroundColor Yellow
}

# Check DynamoDB Tables
Write-Host "3. DynamoDB Tables:" -ForegroundColor White
$tables = aws dynamodb list-tables --region $region --query 'TableNames' --output text 2>&1
if ($tables) {
    Write-Host "   Tables: $tables" -ForegroundColor Cyan
    Write-Host "   Cost: FREE (within 25GB)" -ForegroundColor Green
} else {
    Write-Host "   No tables found" -ForegroundColor Green
}

# Check S3 Buckets
Write-Host "4. S3 Buckets:" -ForegroundColor White
$buckets = aws s3 ls 2>&1 | Where-Object { $_ -like "*microservice*" }
if ($buckets) {
    Write-Host "   $buckets" -ForegroundColor Cyan
    Write-Host "   Cost: FREE (within 5GB)" -ForegroundColor Green
} else {
    Write-Host "   No project buckets found" -ForegroundColor Green
}

# Check Lambda Functions
Write-Host "5. Lambda Functions:" -ForegroundColor White
$lambdas = aws lambda list-functions --region $region --query 'Functions[*].FunctionName' --output text 2>&1
if ($lambdas) {
    Write-Host "   Functions: $lambdas" -ForegroundColor Cyan
    Write-Host "   Cost: FREE (within 1M requests)" -ForegroundColor Green
} else {
    Write-Host "   No Lambda functions found" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Cost Check Commands:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "View costs in AWS Console:" -ForegroundColor Yellow
Write-Host "https://console.aws.amazon.com/billing/home#/bills" -ForegroundColor White
Write-Host ""
Write-Host "To destroy all Terraform resources:" -ForegroundColor Yellow
Write-Host "cd terraform" -ForegroundColor White
Write-Host "terraform destroy" -ForegroundColor White
Write-Host ""
