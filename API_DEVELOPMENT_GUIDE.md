# Complete Guide: Building an API from Scratch

## Overview
This guide covers all steps to build a production-ready REST API using Java, Spring Boot, and AWS services.

---

## Phase 1: Planning & Design (1-2 days)

### Step 1.1: Define Requirements
- [ ] Identify business use case (e.g., Product Management, User Management, Order Processing)
- [ ] List required features and operations (CRUD, search, filtering, etc.)
- [ ] Define user roles and permissions
- [ ] Determine performance requirements (requests/second, response time)
- [ ] Identify integration needs (third-party APIs, databases, messaging)

### Step 1.2: Design API Endpoints
Create an API specification document:

```
GET    /api/products           - List all products
GET    /api/products/{id}      - Get product by ID
POST   /api/products           - Create new product
PUT    /api/products/{id}      - Update product
DELETE /api/products/{id}      - Delete product
GET    /api/products/search    - Search products with filters
```

### Step 1.3: Design Data Model
Define database schema:
```
Product:
  - id (UUID, Primary Key)
  - name (String, required)
  - description (String)
  - price (Decimal, required)
  - category (String)
  - stockQuantity (Integer)
  - createdAt (Timestamp)
  - updatedAt (Timestamp)
```

### Step 1.4: Choose Technology Stack
**For this project:**
- **Language:** Java 17
- **Framework:** Spring Boot 3.2.1
- **Database:** DynamoDB (NoSQL) or RDS (SQL)
- **Authentication:** Spring Security + JWT
- **Documentation:** Swagger/OpenAPI
- **Cloud:** AWS (Lambda, API Gateway, ECS)
- **Infrastructure:** Terraform

---

## Phase 2: Environment Setup (1 day)

### Step 2.1: Install Required Tools
```powershell
# Check installations
java -version          # Java 17+
mvn -version          # Maven 3.9+
docker --version      # Docker 20+
git --version         # Git 2.x+
```

### Step 2.2: Create Project Structure
```powershell
# Using Spring Initializr or manual setup
mvn archetype:generate -DgroupId=com.yourcompany -DartifactId=api-project

# Or use Spring Boot CLI
spring init --dependencies=web,data-jpa,security,actuator myapi
```

### Step 2.3: Setup Version Control
```powershell
git init
git add .
git commit -m "Initial project setup"
git remote add origin <your-repo-url>
git push -u origin main
```

### Step 2.4: Configure Development Environment
Create application configuration files:
- `application.yml` (default)
- `application-local.yml` (local development)
- `application-dev.yml` (development environment)
- `application-prod.yml` (production)

---

## Phase 3: Implementation (3-5 days)

### Step 3.1: Create Domain Model (Entities)
**File:** `src/main/java/com/aws/microservice/model/Product.java`

```java
@DynamoDbBean
public class Product {
    private String id;
    private String name;
    private String description;
    private Double price;
    private Integer stockQuantity;
    private Instant createdAt;
    private Instant updatedAt;
    
    @DynamoDbPartitionKey
    public String getId() { return id; }
    // ... getters and setters
}
```

### Step 3.2: Create DTOs (Data Transfer Objects)
**File:** `src/main/java/com/aws/microservice/dto/ProductRequest.java`

```java
public class ProductRequest {
    @NotBlank
    private String name;
    
    @NotNull
    @Positive
    private Double price;
    
    private String description;
    
    @Min(0)
    private Integer stockQuantity;
    // ... getters and setters with validation
}
```

### Step 3.3: Create Repository Layer
**File:** `src/main/java/com/aws/microservice/repository/ProductRepository.java`

```java
@Repository
public class ProductRepository {
    private final DynamoDbEnhancedClient enhancedClient;
    private final DynamoDbTable<Product> productTable;
    
    public Product save(Product product) { }
    public Optional<Product> findById(String id) { }
    public List<Product> findAll() { }
    public void delete(String id) { }
}
```

### Step 3.4: Create Service Layer (Business Logic)
**File:** `src/main/java/com/aws/microservice/service/ProductService.java`

```java
@Service
public class ProductService {
    private final ProductRepository repository;
    private final SnsClient snsClient;
    
    @Transactional
    public ProductResponse createProduct(ProductRequest request) {
        // 1. Validate input
        // 2. Create entity
        // 3. Save to database
        // 4. Publish event (SNS/SQS)
        // 5. Return response
    }
    
    public ProductResponse getProduct(String id) { }
    public List<ProductResponse> getAllProducts() { }
    public ProductResponse updateProduct(String id, ProductRequest request) { }
    public void deleteProduct(String id) { }
}
```

### Step 3.5: Create Controller Layer (API Endpoints)
**File:** `src/main/java/com/aws/microservice/controller/ProductController.java`

```java
@RestController
@RequestMapping("/api/products")
public class ProductController {
    private final ProductService productService;
    
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse createProduct(@Valid @RequestBody ProductRequest request) {
        return productService.createProduct(request);
    }
    
    @GetMapping("/{id}")
    public ProductResponse getProduct(@PathVariable String id) {
        return productService.getProduct(id);
    }
    
    @GetMapping
    public List<ProductResponse> getAllProducts() {
        return productService.getAllProducts();
    }
    
    @PutMapping("/{id}")
    public ProductResponse updateProduct(
            @PathVariable String id,
            @Valid @RequestBody ProductRequest request) {
        return productService.updateProduct(id, request);
    }
    
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteProduct(@PathVariable String id) {
        productService.deleteProduct(id);
    }
}
```

### Step 3.6: Add Exception Handling
**File:** `src/main/java/com/aws/microservice/exception/GlobalExceptionHandler.java`

```java
@ControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(new ErrorResponse(ex.getMessage()));
    }
    
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorResponse> handleValidationErrors(MethodArgumentNotValidException ex) {
        // Return 400 Bad Request with validation errors
    }
    
    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGenericException(Exception ex) {
        // Return 500 Internal Server Error
    }
}
```

### Step 3.7: Configure AWS Services
**File:** `src/main/java/com/aws/microservice/config/AWSConfig.java`

```java
@Configuration
public class AWSConfig {
    @Bean
    public DynamoDbClient dynamoDbClient() {
        return DynamoDbClient.builder()
                .region(Region.US_EAST_1)
                .build();
    }
    
    @Bean
    public S3Client s3Client() { }
    
    @Bean
    public SnsClient snsClient() { }
}
```

### Step 3.8: Add Health Checks
**File:** `application.yml`

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics
  health:
    dynamodb:
      enabled: true
```

---

## Phase 4: Testing (2-3 days)

### Step 4.1: Unit Tests
**File:** `src/test/java/com/aws/microservice/service/ProductServiceTest.java`

```java
@ExtendWith(MockitoExtension.class)
class ProductServiceTest {
    
    @Mock
    private ProductRepository repository;
    
    @Mock
    private SnsClient snsClient;
    
    @InjectMocks
    private ProductService productService;
    
    @Test
    void testCreateProduct_Success() {
        // Given
        ProductRequest request = new ProductRequest("Test Product", 99.99);
        Product savedProduct = new Product();
        when(repository.save(any())).thenReturn(savedProduct);
        
        // When
        ProductResponse response = productService.createProduct(request);
        
        // Then
        assertNotNull(response);
        verify(repository).save(any());
    }
}
```

### Step 4.2: Integration Tests
**File:** `src/test/java/com/aws/microservice/controller/ProductControllerIntegrationTest.java`

```java
@SpringBootTest
@AutoConfigureMockMvc
class ProductControllerIntegrationTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @Test
    void testCreateProduct_ReturnsCreated() throws Exception {
        String requestBody = """
            {
                "name": "Test Product",
                "price": 99.99,
                "description": "Test Description"
            }
            """;
        
        mockMvc.perform(post("/api/products")
                .contentType(MediaType.APPLICATION_JSON)
                .content(requestBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.name").value("Test Product"));
    }
}
```

### Step 4.3: Manual API Testing
```powershell
# Test with PowerShell
Invoke-RestMethod -Uri "http://localhost:8080/api/products" -Method GET

# Create product
$body = @{
    name = "Test Product"
    price = 99.99
    description = "Description"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

### Step 4.4: Load Testing (Optional)
Use tools like JMeter, Gatling, or Apache Bench:
```powershell
# Apache Bench example
ab -n 1000 -c 10 http://localhost:8080/api/products
```

---

## Phase 5: Documentation (1 day)

### Step 5.1: Add Swagger/OpenAPI Documentation
**File:** `pom.xml`

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.2.0</version>
</dependency>
```

**Access:** `http://localhost:8080/swagger-ui.html`

### Step 5.2: Add API Documentation Annotations
```java
@Tag(name = "Products", description = "Product management APIs")
@RestController
@RequestMapping("/api/products")
public class ProductController {
    
    @Operation(summary = "Create a new product")
    @ApiResponses(value = {
        @ApiResponse(responseCode = "201", description = "Product created"),
        @ApiResponse(responseCode = "400", description = "Invalid input")
    })
    @PostMapping
    public ProductResponse createProduct(@RequestBody ProductRequest request) {
        // ...
    }
}
```

### Step 5.3: Write README Documentation
Create `API_DOCUMENTATION.md` with:
- API endpoint descriptions
- Request/response examples
- Authentication details
- Error codes
- Rate limiting information

---

## Phase 6: Containerization (1 day)

### Step 6.1: Create Dockerfile
**File:** `Dockerfile`

```dockerfile
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

### Step 6.2: Create Docker Compose
**File:** `docker-compose.yml`

```yaml
version: '3.8'
services:
  api:
    build: .
    ports:
      - "8080:8080"
    environment:
      - SPRING_PROFILES_ACTIVE=local
      - AWS_DYNAMODB_ENDPOINT=http://localstack:4566
    depends_on:
      - localstack
  
  localstack:
    image: localstack/localstack:latest
    ports:
      - "4566:4566"
    environment:
      - SERVICES=dynamodb,s3,sns,sqs
```

### Step 6.3: Test Docker Build
```powershell
docker build -t myapi:latest .
docker run -p 8080:8080 myapi:latest
```

---

## Phase 7: Infrastructure as Code (2 days)

### Step 7.1: Create Terraform Modules
```
terraform/
├── main.tf
├── variables.tf
├── outputs.tf
└── modules/
    ├── dynamodb/
    ├── api-gateway/
    ├── lambda/
    ├── ecs/
    └── vpc/
```

### Step 7.2: Define Infrastructure
**File:** `terraform/main.tf`

```hcl
module "dynamodb" {
  source     = "./modules/dynamodb"
  table_name = "products"
  hash_key   = "id"
}

module "api_gateway" {
  source = "./modules/api-gateway"
  name   = "products-api"
}

module "ecs" {
  source       = "./modules/ecs"
  cluster_name = "api-cluster"
  service_name = "products-service"
}
```

### Step 7.3: Deploy Infrastructure
```powershell
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
```

---

## Phase 8: CI/CD Pipeline (1-2 days)

### Step 8.1: Create GitHub Actions Workflow
**File:** `.github/workflows/ci-cd.yml`

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up JDK 17
        uses: actions/setup-java@v3
        with:
          java-version: '17'
          distribution: 'temurin'
      
      - name: Build with Maven
        run: mvn clean package
      
      - name: Run tests
        run: mvn test
      
      - name: Build Docker image
        run: docker build -t myapi:${{ github.sha }} .
      
      - name: Push to ECR (if main branch)
        if: github.ref == 'refs/heads/main'
        run: |
          aws ecr get-login-password | docker login --username AWS --password-stdin
          docker push myapi:${{ github.sha }}
```

### Step 8.2: Setup Deployment Pipeline
- Configure AWS credentials in GitHub Secrets
- Add deployment steps for ECS/Lambda
- Setup blue-green deployment
- Configure rollback strategy

---

## Phase 9: Security (Ongoing)

### Step 9.1: Add Authentication
**File:** `pom.xml`

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

**File:** `SecurityConfig.java`

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/actuator/health").permitAll()
                .requestMatchers("/api/**").authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2.jwt());
        return http.build();
    }
}
```

### Step 9.2: Add Input Validation
- Use `@Valid` and `@Validated` annotations
- Create custom validators
- Sanitize user input
- Validate file uploads

### Step 9.3: Implement Rate Limiting
```java
@RateLimiter(name = "productApi", fallbackMethod = "rateLimitFallback")
@GetMapping
public List<ProductResponse> getAllProducts() {
    return productService.getAllProducts();
}
```

### Step 9.4: Add CORS Configuration
```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOrigins("https://yourdomain.com")
                .allowedMethods("GET", "POST", "PUT", "DELETE");
    }
}
```

---

## Phase 10: Monitoring & Logging (1 day)

### Step 10.1: Add Logging
```java
@Slf4j
@Service
public class ProductService {
    public ProductResponse createProduct(ProductRequest request) {
        log.info("Creating product: {}", request.getName());
        try {
            // ... business logic
            log.info("Product created successfully: {}", product.getId());
        } catch (Exception e) {
            log.error("Error creating product", e);
            throw e;
        }
    }
}
```

### Step 10.2: Configure CloudWatch
**File:** `application.yml`

```yaml
logging:
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"
  level:
    root: INFO
    com.aws.microservice: DEBUG
```

### Step 10.3: Add Metrics
```java
@Component
public class MetricsService {
    private final MeterRegistry meterRegistry;
    
    public void recordProductCreation() {
        meterRegistry.counter("products.created").increment();
    }
}
```

### Step 10.4: Setup Alerts
- Configure CloudWatch Alarms
- Set up SNS notifications
- Define alert thresholds (CPU, memory, error rate)

---

## Phase 11: Deployment to Production (1 day)

### Step 11.1: Pre-deployment Checklist
- [ ] All tests passing
- [ ] Code review completed
- [ ] Security scan completed
- [ ] Performance testing completed
- [ ] Documentation updated
- [ ] Backup plan ready
- [ ] Rollback plan documented

### Step 11.2: Deploy to AWS

**Option A: ECS Deployment**
```powershell
# Push Docker image to ECR
aws ecr get-login-password | docker login --username AWS --password-stdin
docker tag myapi:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/myapi:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/myapi:latest

# Update ECS service
aws ecs update-service --cluster api-cluster --service products-service --force-new-deployment
```

**Option B: Lambda Deployment**
```powershell
# Package application
mvn clean package

# Deploy with AWS SAM or Serverless Framework
sam deploy --guided
```

### Step 11.3: Post-deployment Verification
```powershell
# Check health endpoint
Invoke-RestMethod -Uri "https://api.yourdomain.com/actuator/health"

# Test API endpoints
Invoke-RestMethod -Uri "https://api.yourdomain.com/api/products"

# Monitor logs
aws logs tail /aws/ecs/products-service --follow
```

---

## Quick Start Commands

### Local Development
```powershell
# Start application
mvn spring-boot:run

# Run with specific profile
mvn spring-boot:run -Dspring-boot.run.profiles=local

# Run tests
mvn test

# Build JAR
mvn clean package
```

### Docker Commands
```powershell
# Build image
docker build -t myapi:latest .

# Run container
docker run -p 8080:8080 myapi:latest

# Run with docker-compose
docker-compose up --build

# Stop containers
docker-compose down
```

### AWS Commands
```powershell
# Deploy infrastructure
cd terraform && terraform apply

# Check DynamoDB tables
aws dynamodb list-tables

# View logs
aws logs tail /aws/ecs/products-service --follow

# Check costs
aws ce get-cost-and-usage --time-period Start=2026-01-01,End=2026-01-31 --granularity MONTHLY --metrics BlendedCost
```

---

## Estimated Timeline

| Phase | Duration | Parallel Work Possible |
|-------|----------|------------------------|
| Planning & Design | 1-2 days | No |
| Environment Setup | 1 day | Yes (while waiting for approvals) |
| Implementation | 3-5 days | No (sequential) |
| Testing | 2-3 days | Partially (unit tests while developing) |
| Documentation | 1 day | Yes (during implementation) |
| Containerization | 1 day | Yes (after basic implementation) |
| Infrastructure as Code | 2 days | Partially (can start early) |
| CI/CD Pipeline | 1-2 days | Yes (during testing phase) |
| Security | Ongoing | Yes (integrated throughout) |
| Monitoring & Logging | 1 day | Yes (during implementation) |
| Deployment | 1 day | No (final step) |

**Total Time:** 2-3 weeks for complete production-ready API

**Minimum Viable Product (MVP):** 1 week (Phases 1-4 only)

---

## Common Pitfalls to Avoid

1. ❌ **Skipping tests** → Write tests as you code
2. ❌ **Hardcoding values** → Use configuration files and environment variables
3. ❌ **No error handling** → Always handle exceptions gracefully
4. ❌ **Missing validation** → Validate all inputs
5. ❌ **No logging** → Add comprehensive logging from the start
6. ❌ **Ignoring security** → Implement authentication and authorization early
7. ❌ **Poor documentation** → Document as you build
8. ❌ **No monitoring** → Set up monitoring before production deployment
9. ❌ **Skipping code review** → Always have code reviewed
10. ❌ **No backup plan** → Always have rollback strategy

---

## Resources & References

### Documentation
- Spring Boot: https://spring.io/projects/spring-boot
- AWS SDK for Java: https://aws.amazon.com/sdk-for-java/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws

### Tools
- Spring Initializr: https://start.spring.io/
- Postman/Insomnia: API testing
- Docker Desktop: Containerization
- AWS Console: Cloud management

### Learning
- Spring Boot official guides
- AWS Well-Architected Framework
- RESTful API design best practices
- Microservices patterns

---

## Your Current Project Status

✅ **Completed:**
- Environment setup (Java, Maven, Docker, WSL)
- Project structure created
- Domain model (Product entity)
- Repository layer (DynamoDB)
- Service layer (business logic)
- Controller layer (REST endpoints)
- Exception handling
- AWS configuration
- Docker setup
- Basic documentation

⏳ **In Progress:**
- LocalStack integration (troubleshooting)

📋 **Next Steps:**
1. Fix LocalStack volume issue OR use real AWS DynamoDB
2. Add unit tests (ProductServiceTest)
3. Add integration tests (ProductControllerIntegrationTest)
4. Add Swagger documentation
5. Implement authentication (Spring Security + JWT)
6. Setup CI/CD pipeline (GitHub Actions)
7. Deploy to AWS (ECS or Lambda)

---

**Document Created:** January 17, 2026  
**Last Updated:** January 17, 2026  
**Author:** GitHub Copilot
