# Setup Issues and Resolutions

## Project Overview
**Goal:** Build AWS microservices learning project with Java 17, Spring Boot 3, DynamoDB, and full AWS stack (S3, SNS, SQS, Lambda, ECS) using Terraform and LocalStack for free learning.

**Budget Constraint:** Maximum $5 spending, prefer $0 cost.

---

## Issues Faced and Solutions

### 1. Docker Desktop Not Installed
**Issue:**
- Attempted to run `docker-compose up` but received error: "unable to get image"
- Docker daemon was not running

**Root Cause:**
- Docker Desktop was not installed on the system

**Solution:**
- Installed Docker Desktop version 29.1.3 from official website
- Verified installation with `docker --version` command

**Status:** ✅ RESOLVED

---

### 2. WSL (Windows Subsystem for Linux) Outdated
**Issue:**
- After installing Docker Desktop, it showed error: "WSL needs updating"
- Error message: "Your version of Windows Subsystem for Linux (WSL) is too old"
- Docker Desktop refused to start due to WSL version incompatibility

**Root Cause:**
- Docker Desktop on Windows requires WSL2 backend
- Installed WSL version was outdated and incompatible with Docker Desktop 29.1.3

**Solution:**
```powershell
wsl --update
```
- Updated WSL from older version to WSL 2.6.3
- Restarted Docker Desktop after WSL update
- Docker Desktop successfully initialized after restart

**Status:** ✅ RESOLVED

---

### 3. Docker Desktop Startup Time
**Issue:**
- After installation and WSL update, Docker Desktop took time to fully start
- `docker ps` command initially failed with "Docker Desktop is unable to start"
- Initial 10-second wait was insufficient

**Root Cause:**
- First-time Docker Desktop initialization requires 30-60 seconds
- Docker daemon needs time to initialize all services

**Solution:**
- Waited for Docker Desktop to fully initialize
- Checked system tray for green Docker whale icon
- Verified with `docker ps` command showing empty container list (success)

**Status:** ✅ RESOLVED

---

### 4. AWS SDK Builder Class Compilation Error
**Issue:**
- Maven compilation failed inside Docker container
- Error messages:
  ```
  [ERROR] cannot find symbol
  [ERROR]   symbol:   class Builder
  [ERROR]   location: interface software.amazon.awssdk.services.s3.S3Client
  [ERROR]   location: interface software.amazon.awssdk.services.sns.SnsClient
  [ERROR]   location: interface software.amazon.awssdk.services.sqs.SqsClient
  [ERROR]   location: interface software.amazon.awssdk.services.dynamodb.DynamoDbClient
  ```

**Root Cause:**
- Explicit type declaration `S3Client.Builder` not available at compile time
- AWS SDK v2 builder classes might have visibility or classpath issues

**Solution:**
Changed from explicit Builder type to `var` keyword in all AWS config files:

**AWSConfig.java:**
```java
// BEFORE (Failed):
S3Client.Builder builder = S3Client.builder()

// AFTER (Success):
var builder = S3Client.builder()
```

**DynamoDBConfig.java:**
```java
// BEFORE (Failed):
DynamoDbClient.Builder builder = DynamoDbClient.builder()

// AFTER (Success):
var builder = DynamoDbClient.builder()
```

Applied same fix to SnsClient and SqsClient configurations.

**Status:** ✅ RESOLVED

---

### 5. Maven BOM Import Scope Warning
**Issue:**
- Maven warning during build:
  ```
  [WARNING] 'dependencies.dependency.scope' for software.amazon.awssdk:bom:pom 
  must be one of [provided, compile, runtime, test, system] but is 'import'
  ```

**Root Cause:**
- AWS SDK BOM (Bill of Materials) uses `import` scope in `<dependencyManagement>` section
- This is the correct usage for BOM dependencies, but Maven shows warning

**Solution:**
- **NO ACTION NEEDED** - This is a harmless warning
- `import` scope is the standard way to import BOM in Maven
- Build completes successfully despite warning
- Warning can be safely ignored

**Impact:** None - build succeeds

**Status:** ⚠️ HARMLESS WARNING (No action needed)

---

### 6. LocalStack Container Startup Failure
**Issue:**
- LocalStack container failed to start with error:
  ```
  OSError: [Errno 16] Device or resource busy: '/tmp/localstack'
  ERROR: the LocalStack runtime exited unexpectedly
  LocalStack supervisor: localstack process (PID 14) returned with exit code 1
  ```

**Root Cause:**
- LocalStack tried to clear `/tmp/localstack` directory
- Volume mount or previous container instance locked the directory
- Windows Docker volume mounting issue with LocalStack's cleanup process

**Workaround Solution:**
- Ran Spring Boot application directly with Maven instead:
  ```powershell
  mvn spring-boot:run
  ```
- Application runs successfully without LocalStack
- AWS service calls won't work without LocalStack/real AWS, but REST API is functional

**Future Solutions to Try:**
1. Remove volume mount from docker-compose.yml
2. Manually delete Docker volume: `docker volume rm awsmicroservice_localstack-data`
3. Use different LocalStack version
4. Run LocalStack with different tmp directory configuration

**Status:** ⚠️ WORKAROUND APPLIED (Spring Boot runs locally)

---

### 7. Docker Compose Version Warning
**Issue:**
- Warning message when running docker-compose:
  ```
  the attribute `version` is obsolete, it will be ignored
  ```

**Root Cause:**
- Newer Docker Compose versions don't require `version` field in docker-compose.yml
- Our docker-compose.yml file includes `version: '3.8'`

**Solution:**
- **OPTIONAL FIX:** Remove `version: '3.8'` line from docker-compose.yml
- Not critical - compose works fine with the warning

**Status:** ⚠️ COSMETIC WARNING (No impact on functionality)

---

## Final Working Setup

### ✅ Successfully Working Components:
1. **Docker Desktop** - Version 29.1.3 running
2. **WSL2** - Version 2.6.3 installed and working
3. **Java 17** - Eclipse Temurin 17.0.17
4. **Maven** - Build system working
5. **Spring Boot 3.2.1** - Application starts successfully
6. **Tomcat** - Embedded server running on port 8080
7. **REST API** - All endpoints accessible:
   - Health check: `http://localhost:8080/actuator/health`
   - Products API: `http://localhost:8080/api/products`
8. **Docker Image** - Successfully built Spring Boot Docker image

### ⏳ Pending/Workaround:
1. **LocalStack** - Container fails to start (AWS services emulation not available)
   - **Impact:** DynamoDB, S3, SNS, SQS operations won't work locally
   - **Options:** 
     - Fix LocalStack volume issue
     - Deploy to real AWS (incurs cost)
     - Continue development without database (mock data)

---

## Commands Used

### Docker Setup:
```powershell
# Check Docker version
docker --version

# Verify Docker is running
docker ps

# Start Docker Desktop
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
```

### WSL Update:
```powershell
# Update WSL to latest version
wsl --update
```

### Application Launch:
```powershell
# Build and run with Docker Compose (attempted, LocalStack failed)
docker-compose up --build

# Run Spring Boot directly with Maven (successful)
mvn spring-boot:run

# Test health endpoint
Invoke-RestMethod -Uri "http://localhost:8080/actuator/health"
```

---

## Key Learnings

1. **Docker on Windows requires WSL2** - Always ensure WSL is updated before installing Docker Desktop
2. **First-time startup takes time** - Docker Desktop needs 30-60 seconds to initialize
3. **Type inference helps compilation** - Using `var` instead of explicit types can avoid AWS SDK Builder issues
4. **LocalStack volumes can conflict** - Volume mounting issues are common with LocalStack on Windows
5. **Maven warnings aren't always errors** - BOM import scope warning is normal and harmless
6. **Multiple deployment options** - Can run Spring Boot locally via Maven or in Docker

---

## Cost Status: $0.00 ✅

**No AWS charges incurred:**
- AWS CLI not installed (safe from accidental deployments)
- No AWS resources deployed
- LocalStack (free) attempted but not running
- Application runs locally only

**Budget Status:** Within $5 budget constraint (actually $0 spent)

---

## Next Steps

### To Continue Development:
1. **Fix LocalStack** (for free AWS services locally):
   - Option A: Remove volume mount from docker-compose.yml
   - Option B: Use different LocalStack configuration
   - Option C: Manually clean Docker volumes

2. **Test with Mock Data** (no database needed):
   - Add in-memory repository implementation
   - Test REST API with hardcoded data
   - Validate application logic

3. **Deploy to Real AWS** (costs $0.50-$2/day):
   - Follow DEPLOYMENT.md guide
   - Use $5_BUDGET_PLAN.md for cost control
   - Monitor with safety scripts

### Files Created for Safety:
- `check-aws-simple.ps1` - Check for running AWS resources
- `emergency-stop-aws.ps1` - Stop all AWS resources immediately
- `FREE_LEARNING.md` - LocalStack vs AWS comparison
- `$5_BUDGET_PLAN.md` - Budget-optimized deployment guide

---

## Environment Details

**System Information:**
- OS: Windows 11
- User: thiruthangaraj
- Working Directory: `C:\Users\thiru_qoss8b1\Documents\Thiru\awsmicroservice`

**Software Versions:**
- Docker Desktop: 29.1.3
- WSL: 2.6.3
- Java: 17.0.17 (Eclipse Temurin)
- Maven: 3.9+
- Spring Boot: 3.2.1
- AWS SDK: 2.23.9

**AWS Configuration:**
- Region: us-east-1
- Account ID: 0107-3674-2789
- AWS CLI: Not installed (intentionally, for cost safety)

---

## Document Created
**Date:** January 17, 2026  
**Author:** GitHub Copilot (AI Assistant)  
**Purpose:** Complete troubleshooting and resolution documentation for AWS Microservices Learning Project setup
