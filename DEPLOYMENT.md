# AWS Microservice Deployment Guide

## Architecture Overview

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│   Client    │─────▶│ API Gateway  │─────▶│     ALB     │
└─────────────┘      └──────────────┘      └─────────────┘
                                                    │
                                                    ▼
                     ┌──────────────────────────────────┐
                     │         ECS Cluster              │
                     │  ┌──────────────────────────┐   │
                     │  │  Spring Boot Service     │   │
                     │  │  (Fargate Tasks)         │   │
                     │  └──────────────────────────┘   │
                     └──────────────────────────────────┘
                                    │
                     ┌──────────────┼──────────────┐
                     ▼              ▼              ▼
              ┌──────────┐   ┌──────────┐   ┌──────────┐
              │ DynamoDB │   │    S3    │   │   SNS    │
              └──────────┘   └──────────┘   └──────────┘
                                                    │
                                                    ▼
                                             ┌──────────┐
                                             │   SQS    │
                                             └──────────┘
                                                    │
                                                    ▼
                                             ┌──────────┐
                                             │  Lambda  │
                                             └──────────┘
```

## Prerequisites

1. ✅ AWS Account with appropriate permissions
2. ✅ AWS CLI configured
3. ✅ Terraform installed (v1.0+)
4. ✅ Docker installed and running
5. ✅ JDK 17 installed
6. ✅ Maven 3.8+ installed

## Deployment Steps

### Phase 1: Prepare Application

#### 1.1 Build the Application

```powershell
# Clean and build
mvn clean package -DskipTests

# Verify JAR is created
ls target/*.jar
```

#### 1.2 Build Docker Image

```powershell
# Build image
docker build -t aws-microservice:latest .

# Test locally
docker run -p 8080:8080 `
  -e SPRING_PROFILES_ACTIVE=dev `
  -e AWS_REGION=us-east-1 `
  aws-microservice:latest

# Test health endpoint
curl http://localhost:8080/actuator/health
```

### Phase 2: Setup AWS Container Registry (ECR)

#### 2.1 Create ECR Repository

```powershell
# Set variables
$AWS_REGION = "us-east-1"
$ECR_REPO_NAME = "aws-microservice"

# Create repository
aws ecr create-repository `
  --repository-name $ECR_REPO_NAME `
  --region $AWS_REGION `
  --image-scanning-configuration scanOnPush=true
```

#### 2.2 Push Image to ECR

```powershell
# Get AWS account ID
$AWS_ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)

# Login to ECR
$ECR_URI = "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_URI

# Tag image
docker tag aws-microservice:latest "$ECR_URI/$ECR_REPO_NAME:latest"
docker tag aws-microservice:latest "$ECR_URI/$ECR_REPO_NAME:v1.0.0"

# Push to ECR
docker push "$ECR_URI/$ECR_REPO_NAME:latest"
docker push "$ECR_URI/$ECR_REPO_NAME:v1.0.0"

# Verify
aws ecr describe-images --repository-name $ECR_REPO_NAME --region $AWS_REGION
```

### Phase 3: Deploy Infrastructure with Terraform

#### 3.1 Initialize Terraform Backend (Optional)

If using S3 backend for state:

```powershell
# Create S3 bucket for Terraform state
aws s3 mb s3://terraform-state-bucket-$AWS_ACCOUNT_ID --region $AWS_REGION

# Enable versioning
aws s3api put-bucket-versioning `
  --bucket terraform-state-bucket-$AWS_ACCOUNT_ID `
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table `
  --table-name terraform-state-lock `
  --attribute-definitions AttributeName=LockID,AttributeType=S `
  --key-schema AttributeName=LockID,KeyType=HASH `
  --billing-mode PAY_PER_REQUEST `
  --region $AWS_REGION
```

Update `terraform/main.tf` backend configuration:
```hcl
backend "s3" {
  bucket         = "terraform-state-bucket-<your-account-id>"
  key            = "microservice/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-state-lock"
}
```

#### 3.2 Update ECS Task Definition

Edit `terraform/modules/ecs/main.tf` and update the container image:

```hcl
container_definitions = jsonencode([
  {
    name  = var.project_name
    image = "<account-id>.dkr.ecr.us-east-1.amazonaws.com/aws-microservice:latest"
    # ... rest remains the same
  }
])
```

#### 3.3 Package Lambda Function

```powershell
cd lambda
pip install -r requirements.txt -t .
Compress-Archive -Path index.py,boto3* -DestinationPath lambda.zip -Force
Move-Item lambda.zip ..\terraform\modules\lambda\ -Force
cd ..
```

#### 3.4 Deploy Infrastructure

```powershell
cd terraform

# Initialize (first time only)
terraform init

# Create workspace for environment
terraform workspace new dev
terraform workspace select dev

# Preview changes
terraform plan -var="environment=dev" -out=tfplan

# Apply infrastructure
terraform apply tfplan

# Save important outputs
terraform output > ../terraform-outputs.txt
```

#### 3.5 Verify Deployment

```powershell
# Get outputs
$ALB_DNS = (terraform output -raw alb_url)
$API_URL = (terraform output -raw api_gateway_url)

# Test ALB health check
Invoke-RestMethod -Uri "$ALB_DNS/actuator/health"

# Test API
Invoke-RestMethod -Uri "$API_URL/api/products"
```

### Phase 4: Initialize DynamoDB Table

The table is created by Terraform, but you may want to add initial data:

```powershell
# Create sample product
$product = @{
    id = (New-Guid).ToString()
    name = "Sample Product"
    description = "This is a sample product"
    price = 29.99
    stock = 100
    category = "Sample"
    imageUrl = "https://example.com/sample.jpg"
    createdAt = (Get-Date).ToUniversalTime().ToString("o")
    updatedAt = (Get-Date).ToUniversalTime().ToString("o")
} | ConvertTo-Json

# Insert via API
Invoke-RestMethod -Uri "$ALB_DNS/api/products" -Method Post -Body $product -ContentType "application/json"
```

### Phase 5: Configure SNS & SQS Integration

The Terraform modules create SNS and SQS, but you need to verify the subscription:

```powershell
# List SNS topics
aws sns list-topics --region $AWS_REGION

# List SQS queues
aws sqs list-queues --region $AWS_REGION

# Verify SNS to SQS subscription
$TOPIC_ARN = (terraform output -raw sns_topic_arn)
aws sns list-subscriptions-by-topic --topic-arn $TOPIC_ARN
```

### Phase 6: Deploy Lambda Function

Lambda is deployed by Terraform, but verify:

```powershell
# List Lambda functions
aws lambda list-functions --region $AWS_REGION

# Check Lambda event source mapping (SQS trigger)
$FUNCTION_NAME = (terraform output -raw lambda_function_name)
aws lambda list-event-source-mappings --function-name $FUNCTION_NAME
```

## Post-Deployment Configuration

### 1. Configure Auto Scaling

```powershell
# Create ECS auto scaling target
aws application-autoscaling register-scalable-target `
  --service-namespace ecs `
  --scalable-dimension ecs:service:DesiredCount `
  --resource-id service/aws-microservice-cluster-dev/aws-microservice-service-dev `
  --min-capacity 1 `
  --max-capacity 5

# Create scaling policy
aws application-autoscaling put-scaling-policy `
  --service-namespace ecs `
  --scalable-dimension ecs:service:DesiredCount `
  --resource-id service/aws-microservice-cluster-dev/aws-microservice-service-dev `
  --policy-name cpu-scaling `
  --policy-type TargetTrackingScaling `
  --target-tracking-scaling-policy-configuration file://scaling-policy.json
```

Create `scaling-policy.json`:
```json
{
  "TargetValue": 75.0,
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ECSServiceAverageCPUUtilization"
  },
  "ScaleInCooldown": 300,
  "ScaleOutCooldown": 60
}
```

### 2. Setup CloudWatch Alarms

```powershell
# High CPU alarm
aws cloudwatch put-metric-alarm `
  --alarm-name ecs-high-cpu `
  --alarm-description "Alert when ECS CPU is high" `
  --metric-name CPUUtilization `
  --namespace AWS/ECS `
  --statistic Average `
  --period 300 `
  --evaluation-periods 2 `
  --threshold 80 `
  --comparison-operator GreaterThanThreshold

# DynamoDB throttle alarm
aws cloudwatch put-metric-alarm `
  --alarm-name dynamodb-throttled `
  --alarm-description "Alert on DynamoDB throttling" `
  --metric-name UserErrors `
  --namespace AWS/DynamoDB `
  --statistic Sum `
  --period 60 `
  --evaluation-periods 1 `
  --threshold 10 `
  --comparison-operator GreaterThanThreshold
```

### 3. Configure Custom Domain (Optional)

```powershell
# Create Route53 hosted zone
aws route53 create-hosted-zone --name example.com --caller-reference (Get-Date).Ticks

# Create ACM certificate
aws acm request-certificate `
  --domain-name api.example.com `
  --validation-method DNS `
  --region $AWS_REGION

# Add ALB to Route53
# Get ALB hosted zone ID and DNS name
$ALB_ZONE_ID = (aws elbv2 describe-load-balancers --query "LoadBalancers[0].CanonicalHostedZoneId" --output text)
$ALB_DNS_NAME = (aws elbv2 describe-load-balancers --query "LoadBalancers[0].DNSName" --output text)

# Create Route53 record
aws route53 change-resource-record-sets --hosted-zone-id <zone-id> --change-batch file://route53-change.json
```

## Testing the Deployment

### 1. API Testing

```powershell
# Set API URL
$API_URL = "http://<alb-dns-name>"

# Test health
Invoke-RestMethod -Uri "$API_URL/actuator/health"

# Create product
$product = @{
    name = "Laptop"
    description = "Gaming Laptop"
    price = 1299.99
    stock = 50
    category = "Electronics"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "$API_URL/api/products" -Method Post -Body $product -ContentType "application/json"
$productId = $response.id

# Get product
Invoke-RestMethod -Uri "$API_URL/api/products/$productId"

# List all products
Invoke-RestMethod -Uri "$API_URL/api/products"

# Update product
$update = @{
    name = "Gaming Laptop Pro"
    description = "High-end gaming laptop"
    price = 1599.99
    stock = 40
    category = "Electronics"
} | ConvertTo-Json

Invoke-RestMethod -Uri "$API_URL/api/products/$productId" -Method Put -Body $update -ContentType "application/json"

# Delete product
Invoke-RestMethod -Uri "$API_URL/api/products/$productId" -Method Delete
```

### 2. Monitor Logs

```powershell
# ECS logs
aws logs tail /ecs/aws-microservice-dev --follow --region $AWS_REGION

# Lambda logs
aws logs tail /aws/lambda/aws-microservice-product-processor-dev --follow --region $AWS_REGION

# API Gateway logs
aws logs tail API-Gateway-Execution-Logs_<api-id>/dev --follow --region $AWS_REGION
```

### 3. Check Metrics

```powershell
# CloudWatch dashboard
aws cloudwatch get-dashboard --dashboard-name aws-microservice-dashboard

# ECS service metrics
aws cloudwatch get-metric-statistics `
  --namespace AWS/ECS `
  --metric-name CPUUtilization `
  --dimensions Name=ServiceName,Value=aws-microservice-service-dev `
  --start-time (Get-Date).AddHours(-1).ToUniversalTime() `
  --end-time (Get-Date).ToUniversalTime() `
  --period 300 `
  --statistics Average
```

## Rollback Strategy

If deployment fails:

```powershell
# Rollback ECS to previous task definition
aws ecs update-service `
  --cluster aws-microservice-cluster-dev `
  --service aws-microservice-service-dev `
  --task-definition <previous-task-definition-arn>

# Or destroy infrastructure
cd terraform
terraform destroy -var="environment=dev"
```

## Cost Estimation

### Free Tier Usage (Monthly)
- **DynamoDB**: 25GB storage + 25 read/write capacity units (FREE)
- **Lambda**: 1M requests + 400,000 GB-seconds (FREE)
- **S3**: 5GB storage (FREE)
- **CloudWatch**: 10 custom metrics + 5GB logs (FREE)
- **ECS Fargate**: ~$15-30/month (1 task, 0.5 vCPU, 1GB RAM)
- **ALB**: ~$16/month + data transfer
- **NAT Gateway**: ~$32/month (consider removing for dev)

### Cost Optimization
1. Stop ECS tasks when not in use
2. Use Fargate Spot for non-production
3. Remove NAT Gateways in dev (use public subnets)
4. Set DynamoDB to on-demand pricing
5. Enable CloudWatch log retention (7 days)

## Cleanup

To destroy all resources:

```powershell
cd terraform

# Destroy infrastructure
terraform destroy -var="environment=dev" -auto-approve

# Delete ECR images
aws ecr batch-delete-image `
  --repository-name aws-microservice `
  --image-ids imageTag=latest imageTag=v1.0.0

# Delete ECR repository
aws ecr delete-repository `
  --repository-name aws-microservice `
  --force

# Delete S3 state bucket (if used)
aws s3 rb s3://terraform-state-bucket-$AWS_ACCOUNT_ID --force
```

## Troubleshooting

### ECS Task Fails to Start
```powershell
# Check task logs
aws ecs describe-tasks `
  --cluster aws-microservice-cluster-dev `
  --tasks <task-id>

# Check CloudWatch logs
aws logs tail /ecs/aws-microservice-dev --follow
```

### DynamoDB Access Denied
- Verify IAM role has correct permissions
- Check task role ARN in ECS task definition
- Verify DynamoDB table name matches configuration

### Lambda Not Triggering
- Verify SQS event source mapping exists
- Check Lambda execution role permissions
- Verify SNS to SQS subscription is confirmed

## Next Steps

1. ✅ Setup CI/CD pipeline (GitHub Actions, CodePipeline)
2. ✅ Add monitoring dashboards
3. ✅ Implement blue/green deployments
4. ✅ Add WAF rules to API Gateway
5. ✅ Setup backup and disaster recovery
6. ✅ Implement authentication (Cognito)
7. ✅ Add caching layer (ElastiCache)

## Support

For issues:
1. Check CloudWatch logs
2. Review Terraform state: `terraform show`
3. Verify AWS console for resource status
4. Check security groups and network ACLs

Happy deploying! 🚀
