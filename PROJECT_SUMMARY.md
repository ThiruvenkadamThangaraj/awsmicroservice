# 🚀 AWS Microservice Project - Complete Setup

## ✅ Project Successfully Created!

Your complete AWS microservices project with Spring Boot 3, DynamoDB, and Terraform is now ready!

## 📁 Project Structure

```
awsmicroservice/
├── src/
│   ├── main/
│   │   ├── java/com/aws/microservice/
│   │   │   ├── MicroserviceApplication.java    # Main Spring Boot app
│   │   │   ├── config/                         # AWS & DynamoDB config
│   │   │   ├── controller/                     # REST API controllers
│   │   │   ├── service/                        # Business logic
│   │   │   ├── repository/                     # DynamoDB repositories
│   │   │   ├── model/                          # Domain models
│   │   │   ├── dto/                            # Data transfer objects
│   │   │   └── exception/                      # Exception handling
│   │   └── resources/
│   │       ├── application.yml                 # Main config
│   │       ├── application-local.yml           # Local dev config
│   │       ├── application-dev.yml             # Dev config
│   │       └── application-prod.yml            # Production config
│   └── test/                                   # Unit tests
│
├── terraform/
│   ├── main.tf                                 # Main Terraform config
│   ├── variables.tf                            # Input variables
│   ├── outputs.tf                              # Output values
│   ├── modules.tf                              # Module declarations
│   └── modules/
│       ├── dynamodb/                           # DynamoDB table
│       ├── s3/                                 # S3 bucket
│       ├── sns/                                # SNS topic
│       ├── sqs/                                # SQS queue
│       ├── lambda/                             # Lambda function
│       ├── api-gateway/                        # API Gateway
│       ├── ecs/                                # ECS Fargate
│       ├── eks/                                # EKS cluster
│       ├── vpc/                                # VPC networking
│       └── iam/                                # IAM roles
│
├── lambda/
│   ├── index.py                                # Lambda function code
│   ├── requirements.txt                        # Python dependencies
│   ├── package.sh                              # Package script (Linux)
│   └── package.ps1                             # Package script (Windows)
│
├── localstack-init/
│   └── init-aws.sh                             # LocalStack initialization
│
├── Dockerfile                                  # Container definition
├── docker-compose.yml                          # Local development setup
├── pom.xml                                     # Maven configuration
├── .gitignore                                  # Git ignore rules
├── README.md                                   # Project overview
├── GETTING_STARTED.md                          # Quick start guide
├── DEPLOYMENT.md                               # AWS deployment guide
├── LEARNING.md                                 # Learning resources
├── test-api.sh                                 # API test script
└── start.ps1                                   # Quick start script
```

## 🎯 What's Included

### ✅ Spring Boot Application (Java 17)
- ✅ REST API with full CRUD operations
- ✅ DynamoDB integration with Enhanced Client
- ✅ AWS SDK integration (S3, SNS, SQS)
- ✅ Exception handling and validation
- ✅ Health checks and actuator endpoints
- ✅ Lombok for clean code
- ✅ Unit tests

### ✅ AWS Services (Terraform)
- ✅ **DynamoDB**: NoSQL database with GSI
- ✅ **S3**: Object storage with versioning
- ✅ **SNS**: Pub/sub messaging
- ✅ **SQS**: Message queue with DLQ
- ✅ **Lambda**: Serverless event processing
- ✅ **API Gateway**: API facade with rate limiting
- ✅ **ECS Fargate**: Container orchestration
- ✅ **EKS**: Kubernetes cluster (optional)
- ✅ **VPC**: Network isolation with public/private subnets
- ✅ **IAM**: Roles and policies
- ✅ **CloudWatch**: Logging and monitoring

### ✅ DevOps & Infrastructure
- ✅ Docker multi-stage build
- ✅ Docker Compose for local dev
- ✅ LocalStack for AWS simulation
- ✅ Terraform modules for IaC
- ✅ Environment-specific configs

## 🚀 Quick Start (3 Options)

### Option 1: Quick Start Script (Easiest)
```powershell
.\start.ps1
```
Select option 1 to run with Docker Compose.

### Option 2: Docker Compose
```powershell
docker-compose up --build
```
Application runs at http://localhost:8080

### Option 3: Maven Direct
```powershell
mvn clean package
mvn spring-boot:run -Dspring-boot.run.profiles=local
```

## 📖 Next Steps

### 1. **Local Development** (Read GETTING_STARTED.md)
   - Set up Java 17, Maven, Docker
   - Run application locally
   - Test API endpoints
   - Explore LocalStack

### 2. **Learn AWS Services** (Read LEARNING.md)
   - Understand DynamoDB
   - Explore SNS/SQS patterns
   - Study Lambda functions
   - Learn VPC networking

### 3. **Deploy to AWS** (Read DEPLOYMENT.md)
   - Create AWS account
   - Configure AWS CLI
   - Build and push Docker image
   - Deploy with Terraform
   - Monitor with CloudWatch

## 🧪 Test the API

### Health Check
```powershell
Invoke-RestMethod -Uri http://localhost:8080/actuator/health
```

### Create Product
```powershell
$product = @{
    name = "Laptop"
    description = "Gaming Laptop"
    price = 1299.99
    stock = 50
    category = "Electronics"
} | ConvertTo-Json

Invoke-RestMethod -Uri http://localhost:8080/api/products -Method Post -Body $product -ContentType "application/json"
```

### Get All Products
```powershell
Invoke-RestMethod -Uri http://localhost:8080/api/products
```

## 📚 Documentation

- **README.md** - Project overview and architecture
- **GETTING_STARTED.md** - Detailed setup instructions
- **DEPLOYMENT.md** - Complete AWS deployment guide
- **LEARNING.md** - Learning path and resources

## 🛠️ Technologies Used

- **Backend**: Spring Boot 3.2.1, Java 17
- **Database**: AWS DynamoDB
- **Cloud**: AWS (S3, SNS, SQS, Lambda, ECS, EKS)
- **IaC**: Terraform 1.0+
- **Container**: Docker, Docker Compose
- **Build**: Maven 3.9
- **Testing**: JUnit 5, Mockito

## 🎓 Learning Outcomes

After completing this project, you'll know:
- ✅ Building REST APIs with Spring Boot 3
- ✅ Working with AWS DynamoDB
- ✅ Using AWS SDK for Java
- ✅ Container orchestration with ECS
- ✅ Infrastructure as Code with Terraform
- ✅ Serverless computing with Lambda
- ✅ Event-driven architecture (SNS/SQS)
- ✅ Docker and containerization
- ✅ Cloud monitoring and logging

## 💰 AWS Free Tier

All services configured to use AWS Free Tier:
- DynamoDB: 25GB storage (FREE)
- Lambda: 1M requests/month (FREE)
- S3: 5GB storage (FREE)
- CloudWatch: 10 metrics (FREE)
- ECS Fargate: ~$15-30/month
- ALB: ~$16/month

**Total Cost**: ~$30-50/month for ECS + ALB
**Tip**: Stop ECS tasks when not in use to save costs!

## 🔧 Common Commands

### Development
```powershell
# Build
mvn clean package

# Run tests
mvn test

# Run locally
mvn spring-boot:run

# Build Docker image
docker build -t aws-microservice .
```

### Docker
```powershell
# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Terraform
```powershell
cd terraform
terraform init
terraform plan
terraform apply
terraform destroy
```

### AWS CLI
```powershell
# Configure
aws configure

# Test connection
aws sts get-caller-identity

# List resources
aws dynamodb list-tables
aws s3 ls
aws ecs list-clusters
```

## 🐛 Troubleshooting

### Application won't start
- Check Java version: `java -version` (must be 17)
- Check Docker is running: `docker ps`
- Check ports are available: `netstat -ano | findstr :8080`

### Maven build fails
```powershell
mvn clean install -U
```

### Docker issues
```powershell
docker system prune -a
docker-compose down -v
docker-compose up --build
```

### Terraform errors
```powershell
terraform fmt
terraform validate
terraform plan
```

## 📞 Support

- Check [GETTING_STARTED.md](GETTING_STARTED.md) for setup help
- Read [DEPLOYMENT.md](DEPLOYMENT.md) for AWS deployment
- Review [LEARNING.md](LEARNING.md) for tutorials
- Check logs: `docker-compose logs -f`

## 🎉 What's Next?

1. ✅ Run the application locally
2. ✅ Test all API endpoints
3. ✅ Study the code structure
4. ✅ Read the AWS documentation
5. ✅ Deploy to AWS
6. ✅ Add new features
7. ✅ Build your own project!

## 📄 Project Files Reference

### Essential Files
- `pom.xml` - Maven dependencies and build config
- `Dockerfile` - Container definition
- `docker-compose.yml` - Local development setup
- `terraform/main.tf` - Infrastructure definition

### Configuration
- `src/main/resources/application.yml` - Main config
- `src/main/resources/application-local.yml` - Local settings
- `terraform/variables.tf` - Terraform variables

### Code Entry Points
- `MicroserviceApplication.java` - Spring Boot main class
- `ProductController.java` - REST API endpoints
- `ProductService.java` - Business logic
- `ProductRepository.java` - DynamoDB access

## 🌟 Features

- ✅ Production-ready Spring Boot application
- ✅ Full CRUD REST API
- ✅ AWS DynamoDB integration
- ✅ Event-driven architecture (SNS/SQS/Lambda)
- ✅ Container deployment (ECS/EKS)
- ✅ Infrastructure as Code
- ✅ Local development with LocalStack
- ✅ Health checks and monitoring
- ✅ Exception handling
- ✅ Unit tests
- ✅ Comprehensive documentation

## 🎯 Success Checklist

- [ ] Read README.md
- [ ] Run locally with Docker Compose
- [ ] Test all API endpoints
- [ ] Review code structure
- [ ] Read LEARNING.md
- [ ] Create AWS account
- [ ] Deploy to AWS with Terraform
- [ ] Monitor in CloudWatch
- [ ] Add a new feature
- [ ] Share your learnings!

---

**Ready to start?** Run `.\start.ps1` and select option 1!

**Need help?** Check GETTING_STARTED.md

**Ready to deploy?** Read DEPLOYMENT.md

**Want to learn more?** See LEARNING.md

Happy coding! 🚀
