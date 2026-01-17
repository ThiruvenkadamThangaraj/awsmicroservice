# AWS Microservice - Getting Started Guide

## Prerequisites Setup

### 1. Install Required Tools

#### Java 17
```powershell
# Download from https://adoptium.net/ or use winget
winget install EclipseAdoptium.Temurin.17.JDK
```

#### Maven
```powershell
# Download from https://maven.apache.org/download.cgi
# Add to PATH: C:\apache-maven-3.x.x\bin
mvn --version
```

#### Docker Desktop
```powershell
# Download from https://www.docker.com/products/docker-desktop
# Install and start Docker Desktop
docker --version
```

#### Terraform
```powershell
# Download from https://www.terraform.io/downloads
# Or use chocolatey
choco install terraform
terraform --version
```

#### AWS CLI
```powershell
# Download from https://aws.amazon.com/cli/
# Or use msi installer
aws --version
```

### 2. Configure AWS Credentials

```powershell
aws configure
# AWS Access Key ID: your_access_key
# AWS Secret Access Key: your_secret_key
# Default region name: us-east-1
# Default output format: json
```

## Local Development

### Option 1: Run with Docker Compose (Recommended)

```powershell
# Start all services (LocalStack + Application)
docker-compose up --build

# Application will be available at http://localhost:8080
# LocalStack dashboard at http://localhost:4566
```

### Option 2: Run Spring Boot Directly

```powershell
# Build the application
mvn clean package

# Run with local profile
mvn spring-boot:run -Dspring-boot.run.profiles=local

# Or run the JAR
java -jar target/microservice-1.0.0.jar --spring.profiles.active=local
```

## Testing the API

### Using PowerShell

```powershell
# Health Check
Invoke-RestMethod -Uri http://localhost:8080/actuator/health -Method Get

# Create Product
$body = @{
    name = "Laptop"
    description = "High-performance laptop"
    price = 999.99
    stock = 50
    category = "Electronics"
    imageUrl = "https://example.com/laptop.jpg"
} | ConvertTo-Json

Invoke-RestMethod -Uri http://localhost:8080/api/products -Method Post -Body $body -ContentType "application/json"

# Get All Products
Invoke-RestMethod -Uri http://localhost:8080/api/products -Method Get

# Get Product by ID
Invoke-RestMethod -Uri http://localhost:8080/api/products/{id} -Method Get

# Update Product
$updateBody = @{
    name = "Gaming Laptop"
    description = "High-performance gaming laptop"
    price = 1299.99
    stock = 30
    category = "Electronics"
    imageUrl = "https://example.com/gaming-laptop.jpg"
} | ConvertTo-Json

Invoke-RestMethod -Uri http://localhost:8080/api/products/{id} -Method Put -Body $updateBody -ContentType "application/json"

# Delete Product
Invoke-RestMethod -Uri http://localhost:8080/api/products/{id} -Method Delete
```

## Deploy to AWS

### Step 1: Build Docker Image

```powershell
# Build JAR
mvn clean package -DskipTests

# Build Docker image
docker build -t aws-microservice:latest .

# Test Docker image locally
docker run -p 8080:8080 aws-microservice:latest
```

### Step 2: Push to ECR (Elastic Container Registry)

```powershell
# Get AWS account ID
$AWS_ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)
$AWS_REGION = "us-east-1"

# Create ECR repository
aws ecr create-repository --repository-name aws-microservice --region $AWS_REGION

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

# Tag and push image
docker tag aws-microservice:latest "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/aws-microservice:latest"
docker push "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/aws-microservice:latest"
```

### Step 3: Deploy Infrastructure with Terraform

```powershell
# Navigate to terraform directory
cd terraform

# Initialize Terraform (first time only)
terraform init

# Format Terraform files
terraform fmt -recursive

# Validate Terraform configuration
terraform validate

# Plan infrastructure changes
terraform plan -out=tfplan

# Apply infrastructure
terraform apply tfplan

# Get outputs
terraform output
```

### Step 4: Update ECS Task Definition with ECR Image

After pushing to ECR, update the task definition in `terraform/modules/ecs/main.tf`:

```hcl
container_definitions = jsonencode([
  {
    name  = var.project_name
    image = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${data.aws_region.current.name}.amazonaws.com/aws-microservice:latest"
    # ... rest of configuration
  }
])
```

Then run:
```powershell
terraform apply
```

## Monitoring & Logs

### View CloudWatch Logs

```powershell
# View ECS logs
aws logs tail /ecs/aws-microservice-dev --follow

# View Lambda logs
aws logs tail /aws/lambda/aws-microservice-product-processor-dev --follow
```

### Check ECS Service Status

```powershell
aws ecs describe-services --cluster aws-microservice-cluster-dev --services aws-microservice-service-dev
```

### Check DynamoDB Table

```powershell
# Scan table
aws dynamodb scan --table-name Products

# Get item
aws dynamodb get-item --table-name Products --key '{"id":{"S":"your-product-id"}}'
```

## Troubleshooting

### Application won't start locally
1. Check Java version: `java -version` (should be 17)
2. Check Docker is running: `docker ps`
3. Check LocalStack is healthy: `docker-compose ps`
4. Check application logs: `docker-compose logs app`

### Maven build fails
```powershell
# Clean and rebuild
mvn clean install -U

# Skip tests if needed
mvn clean package -DskipTests
```

### Cannot connect to AWS
1. Verify credentials: `aws sts get-caller-identity`
2. Check region is correct in config
3. Verify IAM permissions for your user

### Terraform errors
```powershell
# Destroy and recreate
terraform destroy
terraform apply

# Check state
terraform show
terraform state list
```

## Cost Optimization Tips

1. **Use Free Tier**: Most services have generous free tiers
2. **Stop ECS Tasks**: When not using, set desired count to 0
3. **Delete Unused Resources**: Run `terraform destroy` when done
4. **Use Fargate Spot**: For non-production workloads
5. **Enable Auto Scaling**: Scale down during off-hours

## Next Steps

1. **Add Authentication**: Implement AWS Cognito or JWT
2. **Add Caching**: Use ElastiCache Redis
3. **Add Monitoring**: CloudWatch dashboards and alarms
4. **Add CI/CD**: GitHub Actions or AWS CodePipeline
5. **Add Tests**: Unit, integration, and E2E tests
6. **Add Documentation**: Swagger/OpenAPI specs

## Useful Commands

```powershell
# Maven
mvn clean                  # Clean build artifacts
mvn compile               # Compile code
mvn test                  # Run tests
mvn package               # Build JAR
mvn spring-boot:run       # Run application

# Docker
docker-compose up         # Start services
docker-compose down       # Stop services
docker-compose logs -f    # View logs
docker ps                 # List containers
docker images             # List images

# Terraform
terraform init            # Initialize
terraform plan            # Preview changes
terraform apply           # Apply changes
terraform destroy         # Destroy infrastructure
terraform output          # Show outputs
terraform state list      # List resources

# AWS CLI
aws s3 ls                 # List S3 buckets
aws dynamodb list-tables  # List DynamoDB tables
aws ecs list-clusters     # List ECS clusters
aws logs tail <log-group> # View logs
```

## Support & Resources

- Spring Boot Docs: https://spring.io/projects/spring-boot
- AWS SDK for Java: https://docs.aws.amazon.com/sdk-for-java/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/
- LocalStack Docs: https://docs.localstack.cloud/

For issues, check the README.md or create an issue in your repository.
