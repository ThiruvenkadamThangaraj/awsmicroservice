# AWS Microservices Learning Path

## 📚 Learning Objectives

This project is designed to help you learn:

1. **AWS Services** (Hands-on experience)
   - DynamoDB (NoSQL Database)
   - S3 (Object Storage)
   - SNS (Pub/Sub Messaging)
   - SQS (Message Queue)
   - Lambda (Serverless Functions)
   - API Gateway (API Management)
   - ECS Fargate (Container Orchestration)
   - EKS (Kubernetes)
   - VPC, IAM, CloudWatch

2. **Spring Boot 3 & Java 17**
   - REST API development
   - Dependency Injection
   - Exception Handling
   - Configuration Management
   - Testing

3. **Infrastructure as Code (Terraform)**
   - Module design
   - State management
   - Resource dependencies
   - Best practices

4. **Docker & Containerization**
   - Multi-stage builds
   - Image optimization
   - Container orchestration

## 🎯 Learning Path

### Week 1: Setup & Basics
- [ ] Set up development environment
- [ ] Understand project structure
- [ ] Run application locally with Docker Compose
- [ ] Test API endpoints
- [ ] Read Spring Boot and DynamoDB basics

**Resources:**
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [DynamoDB Developer Guide](https://docs.aws.amazon.com/dynamodb/)
- [Docker Tutorial](https://docs.docker.com/get-started/)

### Week 2: AWS Services Deep Dive
- [ ] Create AWS Free Tier account
- [ ] Learn DynamoDB concepts (partition key, GSI)
- [ ] Understand SNS & SQS patterns
- [ ] Explore Lambda functions
- [ ] Study S3 storage patterns

**Exercises:**
1. Create a DynamoDB table manually in AWS Console
2. Send test messages to SQS
3. Deploy a simple Lambda function
4. Upload files to S3 bucket

**Resources:**
- [AWS Getting Started](https://aws.amazon.com/getting-started/)
- [DynamoDB Best Practices](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/best-practices.html)

### Week 3: Terraform & IaC
- [ ] Learn Terraform basics
- [ ] Understand modules and state
- [ ] Deploy infrastructure to AWS
- [ ] Modify existing modules
- [ ] Create custom module

**Exercises:**
1. Deploy DynamoDB table with Terraform
2. Add tags to resources
3. Create a new S3 bucket module
4. Implement remote state backend

**Resources:**
- [Terraform Getting Started](https://learn.hashicorp.com/terraform)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

### Week 4: Container Deployment
- [ ] Build Docker image
- [ ] Push to ECR
- [ ] Deploy to ECS Fargate
- [ ] Configure Auto Scaling
- [ ] Set up monitoring

**Exercises:**
1. Optimize Docker image size
2. Configure health checks
3. Set up CloudWatch alarms
4. Implement blue/green deployment

**Resources:**
- [ECS Workshop](https://ecsworkshop.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

## 🛠️ Hands-On Exercises

### Exercise 1: Add New API Endpoint

Create a new endpoint to search products by category.

**Steps:**
1. Add method in `ProductRepository.java`
2. Add method in `ProductService.java`
3. Add endpoint in `ProductController.java`
4. Write unit tests
5. Test locally

**Solution Path:** `exercises/ex1-category-search.md`

### Exercise 2: Implement S3 Image Upload

Add functionality to upload product images to S3.

**Steps:**
1. Create `S3Service.java`
2. Add upload method
3. Update `ProductService` to use S3
4. Update API to accept file uploads
5. Configure CORS

**Solution Path:** `exercises/ex2-s3-upload.md`

### Exercise 3: Add Lambda Processing Logic

Enhance Lambda to send email notifications.

**Steps:**
1. Install boto3 SES client
2. Update `lambda/index.py`
3. Add email template
4. Configure SES
5. Test with SQS messages

**Solution Path:** `exercises/ex3-lambda-notifications.md`

### Exercise 4: Implement Caching

Add Redis caching for product lookups.

**Steps:**
1. Add ElastiCache module in Terraform
2. Add Spring Data Redis dependency
3. Configure `@Cacheable` annotations
4. Test cache performance
5. Monitor cache hit rate

**Solution Path:** `exercises/ex4-caching.md`

### Exercise 5: Add Authentication

Implement JWT-based authentication.

**Steps:**
1. Add Spring Security dependency
2. Create JWT utility class
3. Add authentication filter
4. Secure API endpoints
5. Create login/register endpoints

**Solution Path:** `exercises/ex5-authentication.md`

## 📖 Study Topics

### DynamoDB Concepts
- **Partition Key**: Primary key for item distribution
- **Sort Key**: Secondary key for sorting within partition
- **GSI (Global Secondary Index)**: Query on non-primary attributes
- **LSI (Local Secondary Index)**: Alternate sort key
- **Capacity Modes**: On-demand vs Provisioned
- **Streams**: Capture table changes

### Spring Boot Architecture
```
Controller (REST) → Service (Business Logic) → Repository (Data Access)
                ↓
         Exception Handler
                ↓
         DTO Mapper
```

### AWS Messaging Patterns
```
SNS (Fan-out) → Multiple SQS Queues → Lambda Functions
     ↓
  Multiple Subscribers
```

### Terraform Module Structure
```
terraform/
├── modules/          # Reusable modules
│   ├── dynamodb/
│   ├── s3/
│   └── ...
├── environments/     # Environment configs
│   ├── dev/
│   └── prod/
└── main.tf          # Root configuration
```

## 🧪 Testing Scenarios

### Unit Tests
- Repository methods
- Service business logic
- DTO mappings
- Validation

### Integration Tests
- API endpoints
- Database operations
- AWS service integration

### Load Tests
- Use Apache JMeter or Gatling
- Test API under load
- Monitor CloudWatch metrics

## 📊 Monitoring & Observability

### Key Metrics to Monitor
1. **Application Metrics**
   - Request count
   - Response time
   - Error rate
   - JVM memory usage

2. **DynamoDB Metrics**
   - Read/Write capacity
   - Throttled requests
   - Item count

3. **ECS Metrics**
   - CPU utilization
   - Memory utilization
   - Task count

4. **Lambda Metrics**
   - Invocation count
   - Duration
   - Error count

### Creating Dashboards
```powershell
# Create CloudWatch dashboard
aws cloudwatch put-dashboard --dashboard-name my-dashboard --dashboard-body file://dashboard.json
```

## 🚀 Advanced Topics

### 1. Implement Circuit Breaker
Use Resilience4j for fault tolerance:
```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
```

### 2. Add API Rate Limiting
Implement token bucket algorithm or use AWS WAF.

### 3. Multi-Region Deployment
- DynamoDB Global Tables
- Route53 failover
- Cross-region replication

### 4. Cost Optimization
- Use Fargate Spot
- DynamoDB On-Demand pricing
- S3 Intelligent Tiering
- Lambda provisioned concurrency

## 📝 Projects to Extend Learning

1. **E-commerce Backend**: Full product catalog with orders, payments
2. **Blog Platform**: Posts, comments, user management
3. **IoT Data Pipeline**: Sensor data ingestion and processing
4. **Social Media API**: Posts, followers, timeline

## 🎓 Certification Path

This project helps prepare for:
- **AWS Certified Solutions Architect - Associate**
- **AWS Certified Developer - Associate**
- **HashiCorp Terraform Associate**

## 📚 Recommended Reading

### Books
- "AWS Certified Solutions Architect Study Guide"
- "Spring Boot in Action"
- "Terraform: Up & Running"
- "Building Microservices" by Sam Newman

### Online Courses
- A Cloud Guru: AWS Solutions Architect
- Udemy: Spring Boot Microservices
- LinkedIn Learning: Terraform
- AWS Free Training: https://aws.amazon.com/training/

## 🤝 Contributing

Share your learning:
1. Document your experiments
2. Create example use cases
3. Write blog posts
4. Present at meetups

## 💡 Tips for Success

1. **Start Small**: Deploy one service at a time
2. **Read Logs**: CloudWatch is your friend
3. **Use Free Tier**: Stay within limits
4. **Break Things**: Learn by experimenting
5. **Ask Questions**: AWS forums, StackOverflow
6. **Document**: Keep notes of what you learn

## 🔗 Useful Links

- [AWS Documentation](https://docs.aws.amazon.com/)
- [Spring Guides](https://spring.io/guides)
- [Terraform Registry](https://registry.terraform.io/)
- [Docker Hub](https://hub.docker.com/)
- [GitHub Actions](https://github.com/features/actions)

---

Happy Learning! 🎉

Remember: The best way to learn is by doing. Don't be afraid to break things in your dev environment!
