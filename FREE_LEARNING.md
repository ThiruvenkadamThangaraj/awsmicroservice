# 🎓 FREE Learning Path - Zero AWS Charges

## ⚠️ IMPORTANT: Avoid AWS Charges

This guide ensures you learn AWS microservices **WITHOUT any charges to your bank account**.

## 🆓 Option 1: LocalStack (Recommended - 100% FREE)

LocalStack runs ALL AWS services locally on your computer. **No AWS account needed. No charges. Ever.**

### What You Get FREE:
- ✅ DynamoDB (local)
- ✅ S3 (local)
- ✅ SNS (local)
- ✅ SQS (local)
- ✅ Lambda (local)
- ✅ Everything works exactly like real AWS!

### Quick Start (100% FREE):

```powershell
# Start everything locally
docker-compose up --build

# Your application runs at http://localhost:8080
# LocalStack runs at http://localhost:4566

# Test the API
Invoke-RestMethod -Uri http://localhost:8080/actuator/health

# Create a product
$product = @{
    name = "Test Laptop"
    description = "Learning project"
    price = 999.99
    stock = 10
    category = "Electronics"
} | ConvertTo-Json

Invoke-RestMethod -Uri http://localhost:8080/api/products -Method Post -Body $product -ContentType "application/json"

# Get all products
Invoke-RestMethod -Uri http://localhost:8080/api/products
```

### What You Can Learn (100% FREE):
- ✅ DynamoDB operations
- ✅ S3 file upload/download
- ✅ SNS/SQS messaging
- ✅ Lambda functions
- ✅ REST API development
- ✅ Docker and containers
- ✅ Spring Boot development

### Stop Everything (No charges):
```powershell
# Press Ctrl+C to stop
# Or
docker-compose down
```

## 🎯 Option 2: AWS Free Tier (Use with CAUTION)

**⚠️ WARNING**: Some services can charge you if you exceed limits!

### Safe Services (Forever Free):
- ✅ **DynamoDB**: 25GB storage, 25 read/write units - **FREE FOREVER**
- ✅ **Lambda**: 1M requests/month - **FREE FOREVER**

### Risky Services (Can charge you):
- ⚠️ **ECS Fargate**: ~$15-30/month - **NOT FREE**
- ⚠️ **ALB**: ~$16/month - **NOT FREE**
- ⚠️ **NAT Gateway**: ~$32/month - **NOT FREE**
- ⚠️ **EKS**: ~$72/month - **NOT FREE**

## 🛡️ SAFE AWS Learning Path (If you must use AWS)

### Step 1: Set Budget Alerts (MANDATORY)

```powershell
# Create a $1 budget alert
aws budgets create-budget `
  --account-id 010736742789 `
  --budget file://budget.json `
  --notifications-with-subscribers file://notifications.json
```

Create `budget.json`:
```json
{
  "BudgetName": "LearningBudget",
  "BudgetLimit": {
    "Amount": "1",
    "Unit": "USD"
  },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST"
}
```

Create `notifications.json`:
```json
[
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
]
```

### Step 2: Deploy ONLY DynamoDB (Safe & Free)

```powershell
cd terraform

# Create a minimal, free-only terraform config
# Edit terraform/modules.tf and COMMENT OUT expensive services:
# - ECS module (costs money)
# - EKS module (costs money)
# - NAT Gateway in VPC (costs money)

# Deploy only DynamoDB
terraform init
terraform apply -target=module.dynamodb -var="environment=dev"
```

### Step 3: Update Application to Use Real DynamoDB

Update `src/main/resources/application-dev.yml`:
```yaml
aws:
  region: us-east-1
  dynamodb:
    table-name: Products
    # Remove endpoint - use real DynamoDB
```

Run locally but connect to AWS DynamoDB:
```powershell
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

### Step 4: Cleanup (IMPORTANT - Avoid charges)

```powershell
# Destroy everything when done
cd terraform
terraform destroy -auto-approve

# Verify nothing is left
aws dynamodb list-tables
aws s3 ls
```

## 💰 Cost Comparison

| Service | LocalStack | AWS Free Tier | AWS Paid |
|---------|-----------|---------------|----------|
| DynamoDB | FREE | FREE | FREE (25GB) |
| S3 | FREE | FREE | $0.023/GB |
| SNS/SQS | FREE | FREE | Nearly FREE |
| Lambda | FREE | FREE | FREE (1M req) |
| ECS Fargate | FREE | ❌ $15-30/mo | $15-30/mo |
| ALB | FREE | ❌ $16/mo | $16/mo |
| NAT Gateway | FREE | ❌ $32/mo | $32/mo |
| EKS | FREE | ❌ $72/mo | $72/mo |

## 🎓 Recommended Learning Timeline

### Week 1-2: LocalStack Only (100% FREE)
```powershell
# Run everything locally
docker-compose up

# Learn and practice:
- Create/Read/Update/Delete products
- Understand DynamoDB
- Test SNS/SQS messaging
- Explore Lambda functions
```

### Week 3: DynamoDB Only on AWS (FREE)
```powershell
# Deploy only DynamoDB table
terraform apply -target=module.dynamodb

# Connect your local app to real AWS DynamoDB
mvn spring-boot:run -Dspring-boot.run.profiles=dev

# Practice real AWS
# CLEANUP when done: terraform destroy
```

### Week 4+: Keep Using LocalStack (FREE)
```powershell
# Continue learning with LocalStack
# No need for real AWS for learning
```

## 🚨 DANGER ZONES (Avoid These)

### ❌ DO NOT Deploy These (They cost money):
```powershell
# ❌ DO NOT RUN:
terraform apply  # This deploys EVERYTHING including expensive services

# ❌ DO NOT Create:
- ECS Clusters
- Load Balancers (ALB/NLB)
- NAT Gateways
- EKS Clusters
- RDS Databases
```

### ✅ SAFE Services Only:
```powershell
# ✅ SAFE to deploy:
- DynamoDB tables (FREE - 25GB)
- S3 buckets (FREE - 5GB)
- Lambda functions (FREE - 1M requests)
- SNS topics (FREE - 1M publishes)
- SQS queues (FREE - 1M requests)
```

## 🛠️ My Recommended Approach for YOU

**Just use LocalStack!** Here's why:

1. ✅ **100% FREE** - No credit card, no charges, no surprises
2. ✅ **Full AWS experience** - Same APIs, same behavior
3. ✅ **Faster** - No internet needed, instant responses
4. ✅ **No cleanup needed** - Just stop docker-compose
5. ✅ **Learn everything** - All AWS services available

```powershell
# This is ALL you need:
.\start.ps1
# Select option 1

# Practice for weeks/months with ZERO cost
# Learn DynamoDB, S3, SNS, SQS, Lambda - all FREE
# When you're confident, THEN try real AWS
```

## 📧 Get Email Alerts (If using AWS)

Set up billing alerts:
1. Go to AWS Console → Billing
2. Click "Billing preferences"
3. Enable "Receive Billing Alerts"
4. Add your email
5. Set alert for $1 threshold

## 🔒 Safety Checklist

Before using real AWS, check:
- [ ] Budget alert set to $1
- [ ] Email notifications enabled
- [ ] Only deploying FREE services
- [ ] Avoiding ECS/EKS/ALB/NAT Gateway
- [ ] Know how to destroy resources: `terraform destroy`

## 🎯 Final Recommendation

**For Learning: Use LocalStack (100% FREE)**

```powershell
# Start
docker-compose up

# Learn everything
# Stop when done
docker-compose down

# Total cost: $0.00
```

Only use real AWS when:
- ✅ You need to show something to others
- ✅ You're building a real product
- ✅ You understand the costs
- ✅ You have budget approval

---

**Remember**: Learning should be FREE. Use LocalStack! 🎓
