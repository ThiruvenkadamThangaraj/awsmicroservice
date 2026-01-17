# AWS Microservice with Spring Boot & Terraform

A comprehensive AWS microservices project using Spring Boot 3 (JDK 17), DynamoDB, and Terraform for infrastructure as code.

## Architecture

- **API Service**: Spring Boot 3 REST API with DynamoDB integration
- **AWS Services**: S3, SNS, SQS, Lambda, API Gateway, ECS, EKS
- **Infrastructure**: Terraform modules for all AWS resources
- **Container**: Docker & ECS Fargate deployment

## Prerequisites

- JDK 17
- Maven 3.8+
- Docker & Docker Compose
- Terraform 1.0+
- AWS CLI configured with credentials
- AWS Account with Free Tier

## Project Structure

```
.
├── src/                          # Spring Boot application
│   └── main/
│       ├── java/
│       │   └── com/aws/microservice/
│       │       ├── controller/   # REST controllers
│       │       ├── service/      # Business logic
│       │       ├── repository/   # DynamoDB repositories
│       │       ├── model/        # Domain models
│       │       ├── dto/          # Data transfer objects
│       │       └── config/       # AWS configuration
│       └── resources/
│           └── application.yml   # Application config
├── terraform/                    # Infrastructure as Code
│   ├── modules/                  # Reusable Terraform modules
│   │   ├── dynamodb/
│   │   ├── s3/
│   │   ├── sns/
│   │   ├── sqs/
│   │   ├── lambda/
│   │   ├── api-gateway/
│   │   ├── ecs/
│   │   ├── eks/
│   │   ├── vpc/
│   │   └── iam/
│   ├── environments/             # Environment-specific configs
│   │   ├── dev/
│   │   └── prod/
│   └── main.tf                   # Root Terraform config
├── lambda/                       # Lambda function code
├── Dockerfile                    # Container definition
├── docker-compose.yml            # Local development
└── pom.xml                       # Maven configuration
```

## Quick Start

### 1. Local Development

```bash
# Run with Docker Compose (includes LocalStack for AWS services)
docker-compose up

# Or run Spring Boot directly
mvn spring-boot:run
```

API will be available at: http://localhost:8080

### 2. Deploy Infrastructure

```bash
cd terraform

# Initialize Terraform
terraform init

# Plan infrastructure changes
terraform plan

# Apply infrastructure
terraform apply
```

### 3. Build & Deploy Application

```bash
# Build JAR
mvn clean package

# Build Docker image
docker build -t aws-microservice .

# Push to ECR (update with your ECR URL)
docker tag aws-microservice:latest <account-id>.dkr.ecr.<region>.amazonaws.com/aws-microservice:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/aws-microservice:latest

# Deploy to ECS (Terraform handles this)
cd terraform
terraform apply
```

## API Endpoints

### Products API

- `GET /api/products` - List all products
- `GET /api/products/{id}` - Get product by ID
- `POST /api/products` - Create new product
- `PUT /api/products/{id}` - Update product
- `DELETE /api/products/{id}` - Delete product

### Health Check

- `GET /actuator/health` - Application health status

## AWS Services Used

1. **DynamoDB** - NoSQL database for product data
2. **S3** - File storage for product images
3. **SNS** - Notifications for product updates
4. **SQS** - Message queue for async processing
5. **Lambda** - Serverless functions for data processing
6. **API Gateway** - API facade and rate limiting
7. **ECS Fargate** - Container orchestration
8. **EKS** - Kubernetes cluster (optional)
9. **VPC** - Network isolation
10. **IAM** - Identity and access management

## Configuration

### AWS Credentials

Set up AWS credentials:

```bash
aws configure
```

Or use environment variables:

```bash
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_REGION=us-east-1
```

### Application Properties

Edit `src/main/resources/application.yml`:

```yaml
aws:
  region: us-east-1
  dynamodb:
    table-name: Products
```

## Testing

```bash
# Run unit tests
mvn test

# Run integration tests
mvn verify

# Test API endpoints
curl http://localhost:8080/api/products
```

## Monitoring

- **CloudWatch Logs** - Application logs
- **CloudWatch Metrics** - Custom metrics
- **X-Ray** - Distributed tracing
- **Spring Boot Actuator** - Health & metrics endpoints

## Cost Optimization

All services are configured to use AWS Free Tier:
- DynamoDB: 25GB storage, 25 read/write capacity units
- S3: 5GB storage, 20,000 GET requests
- Lambda: 1M requests/month, 400,000 GB-seconds
- ECS Fargate: Calculate costs based on vCPU and memory

## Learning Resources

- [AWS SDK for Java](https://docs.aws.amazon.com/sdk-for-java/)
- [DynamoDB Developer Guide](https://docs.aws.amazon.com/dynamodb/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Spring Boot AWS](https://spring.io/guides/gs/spring-boot/)

## Troubleshooting

### DynamoDB Connection Issues
- Verify AWS credentials are configured
- Check IAM permissions for DynamoDB access
- Ensure table exists in correct region

### Docker Build Issues
- Verify JDK 17 is installed
- Check Maven can download dependencies
- Ensure Docker daemon is running

## License

MIT License
