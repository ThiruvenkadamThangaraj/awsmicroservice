# 💵 $5 AWS Learning Budget Plan

## 🎯 What You'll Learn with $5

With $5, you can safely deploy and learn:
- ✅ DynamoDB (FREE - $0)
- ✅ S3 (FREE - $0)
- ✅ Lambda (FREE - $0)
- ✅ SNS/SQS (FREE - $0)
- ✅ ECS Fargate for 3-4 days (~$3-4)
- ✅ Application Load Balancer for 3 days (~$1.50)

**Total: ~$4.50 for 3 days of learning**

## 🛡️ Step 1: Set $5 Budget Alert (MANDATORY)

```powershell
# Set a strict $5 budget with alerts
aws budgets create-budget `
  --account-id 010736742789 `
  --budget '{
    "BudgetName": "Learning5Dollar",
    "BudgetLimit": {
      "Amount": "5",
      "Unit": "USD"
    },
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST"
  }' `
  --notifications-with-subscribers '[
    {
      "Notification": {
        "NotificationType": "ACTUAL",
        "ComparisonOperator": "GREATER_THAN",
        "Threshold": 80
      },
      "Subscribers": [
        {
          "SubscriptionType": "EMAIL",
          "Address": "your-email@example.com"
        }
      ]
    }
  ]'
```

Or set it manually in AWS Console:
1. Go to **AWS Billing** → **Budgets**
2. Click **Create budget**
3. Choose **Cost budget**
4. Set amount: **$5**
5. Add your email for alerts at **$4** (80% threshold)

## 📦 Step 2: Deploy Cost-Optimized Infrastructure

I've created a modified Terraform config that deploys only what's needed:

```powershell
cd terraform

# Initialize
terraform init

# Deploy safe services only
terraform apply `
  -target=module.dynamodb `
  -target=module.s3 `
  -target=module.sns `
  -target=module.sqs `
  -target=module.lambda `
  -var="environment=dev" `
  -auto-approve
```

**Cost for this: $0.00** (All free tier)

## 🚀 Step 3: Deploy Application (Optional - Costs Money)

If you want to deploy the containerized app:

```powershell
# Build and push to ECR
$AWS_ACCOUNT_ID = "010736742789"
$AWS_REGION = "us-east-1"

# Create ECR repository
aws ecr create-repository --repository-name aws-microservice --region $AWS_REGION

# Build application
mvn clean package -DskipTests

# Build Docker image
docker build -t aws-microservice:latest .

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

# Tag and push
docker tag aws-microservice:latest "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/aws-microservice:latest"
docker push "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/aws-microservice:latest"

# Deploy ECS (this will cost money)
terraform apply `
  -target=module.vpc `
  -target=module.iam `
  -target=module.ecs `
  -var="environment=dev"
```

**Cost estimate:**
- ECS Fargate (0.5 vCPU, 1GB RAM): ~$1.00/day
- Application Load Balancer: ~$0.53/day
- **Total: ~$1.50/day**

## 📊 Step 4: Monitor Your Costs Daily

### Check current costs:
```powershell
# Check today's cost
aws ce get-cost-and-usage `
  --time-period Start=2026-01-17,End=2026-01-18 `
  --granularity DAILY `
  --metrics UnblendedCost

# Check by service
aws ce get-cost-and-usage `
  --time-period Start=2026-01-17,End=2026-01-18 `
  --granularity DAILY `
  --metrics UnblendedCost `
  --group-by Type=DIMENSION,Key=SERVICE
```

### View in AWS Console:
1. Go to **AWS Billing** → **Cost Explorer**
2. View daily costs
3. Filter by service

## 🎓 3-Day Learning Plan ($4.50 total)

### Day 1: Free Services Only ($0)
```powershell
# Deploy DynamoDB, S3, SNS, SQS, Lambda
terraform apply -target=module.dynamodb -target=module.s3 -target=module.sns -target=module.sqs -target=module.lambda

# Run app locally, connect to AWS DynamoDB
mvn spring-boot:run -Dspring-boot.run.profiles=dev

# Test API locally with real AWS backend
# Learn: DynamoDB, Lambda, SNS, SQS
```
**Cost: $0**

### Day 2-3: Deploy Full App ($3-4.50)
```powershell
# Deploy VPC, IAM, ECS
terraform apply

# Test live application
# Learn: ECS, ALB, VPC, networking
```
**Cost: ~$1.50/day × 3 days = $4.50**

### Day 4: CLEANUP (CRITICAL)
```powershell
# Destroy everything
cd terraform
terraform destroy -auto-approve

# Verify nothing is left
aws ecs list-clusters
aws ec2 describe-load-balancers
aws dynamodb list-tables

# Delete ECR images
aws ecr batch-delete-image `
  --repository-name aws-microservice `
  --image-ids imageTag=latest

aws ecr delete-repository `
  --repository-name aws-microservice `
  --force
```

## 💰 Cost Breakdown

| Days | Services | Daily Cost | Total |
|------|----------|------------|-------|
| 3 days | DynamoDB, S3, Lambda, SNS, SQS | $0.00 | $0.00 |
| 3 days | ECS Fargate (0.5 vCPU, 1GB) | $1.00 | $3.00 |
| 3 days | Application Load Balancer | $0.53 | $1.59 |
| **TOTAL** | | | **$4.59** |

## 🚨 Cost Alerts Setup

Set multiple alerts:

| Threshold | Amount | Action |
|-----------|--------|--------|
| 50% | $2.50 | Warning email |
| 80% | $4.00 | **STOP LEARNING, CLEANUP** |
| 100% | $5.00 | **DESTROY EVERYTHING** |

## ⏰ Auto-Shutdown Reminder

Set calendar reminders:
- **Day 1** (Today): Deploy free services
- **Day 2**: Check costs ($0-1)
- **Day 3**: Check costs ($1.50-3)
- **Day 4**: **DESTROY EVERYTHING**

## 🎯 Budget-Optimized Learning Path

### Option A: Maximum Learning Time (Recommended)
```
Day 1-2: DynamoDB + S3 + Lambda only ($0)
Day 3-5: Add ECS for 3 days ($4.50)
Day 6: Cleanup
Total: $4.50
```

### Option B: Full Experience
```
Day 1: All services ($1.50)
Day 2: Keep running ($3.00)
Day 3: Cleanup in evening ($4.50)
Total: $4.50
```

### Option C: Ultra-Safe
```
Week 1-4: DynamoDB + Lambda only ($0)
Never deploy ECS/ALB
Total: $0.00 (stay in free tier)
```

## 🔒 Safety Checklist

Before deploying:
- [ ] $5 budget alert configured
- [ ] Email notifications enabled
- [ ] Calendar reminder set for cleanup
- [ ] Understand `terraform destroy` command
- [ ] Know how to check costs in console

## 📱 Monitor Costs on Phone

1. Install **AWS Console Mobile App**
2. Enable push notifications
3. Check costs daily

## 🛑 Emergency Stop

If costs exceed $4:

```powershell
# STOP EVERYTHING IMMEDIATELY
cd terraform
terraform destroy -auto-approve -parallelism=20

# Force delete if needed
aws ecs update-service --cluster aws-microservice-cluster-dev --service aws-microservice-service-dev --desired-count 0
aws ecs delete-service --cluster aws-microservice-cluster-dev --service aws-microservice-service-dev --force
```

## 📧 Notification Email Template

Subject: **AWS Learning Budget Alert**

Dear Learner,

Your AWS spending has reached **$X.XX** of your $5.00 budget.

**Action Required:**
- If > $4.00: Run `terraform destroy` NOW
- If > $5.00: EMERGENCY - Destroy all resources

Keep learning safely!

## 🎓 What You'll Master

With this $5 investment:
- ✅ Real AWS DynamoDB operations
- ✅ S3 file storage
- ✅ SNS/SQS messaging patterns
- ✅ Lambda serverless functions
- ✅ ECS container orchestration
- ✅ Load balancing
- ✅ VPC networking
- ✅ IAM security
- ✅ CloudWatch monitoring
- ✅ Infrastructure as Code with Terraform

**Worth way more than $5 in knowledge!**

## 🚀 Ready to Start?

1. **Set budget alert** (do this FIRST!)
2. **Deploy free services** (DynamoDB, S3, Lambda)
3. **Test everything** with app running locally
4. **Optional**: Deploy ECS for 3 days
5. **CLEANUP** before day 4

---

**Remember**: $5 can give you 3-4 days of hands-on AWS learning. Make it count!
