# Local Testing Guide

## Current Status
✅ **Application is running on http://localhost:8080**  
✅ **Health check passed**

---

## Quick Test Commands

### 1. Health Check (Working ✅)
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/actuator/health"
```

**Expected Response:**
```json
{
  "status": "UP",
  "components": {
    "diskSpace": { "status": "UP" },
    "ping": { "status": "UP" }
  }
}
```

---

### 2. Test API Endpoints

**Note:** Since LocalStack is not running, DynamoDB operations will fail. The API will return errors for database operations, but we can test:
- ✅ API routing and controller logic
- ✅ Request validation
- ✅ Error handling
- ✅ Response formatting

#### Test 1: Get All Products (Will fail without DB)
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/products" -ErrorAction Continue
```

**Expected:** Error connecting to DynamoDB (this is normal without LocalStack/AWS)

#### Test 2: Get Product by ID
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/products/test-123" -ErrorAction Continue
```

#### Test 3: Create Product (Test Validation)
```powershell
# Valid request
$body = @{
    name = "Test Laptop"
    description = "High-performance laptop"
    price = 1299.99
    category = "Electronics"
    stockQuantity = 50
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body `
    -ErrorAction Continue
```

#### Test 4: Invalid Request (Test Validation)
```powershell
# Missing required field (name) - should return 400 Bad Request
$invalidBody = @{
    price = 99.99
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/products" `
    -Method POST `
    -ContentType "application/json" `
    -Body $invalidBody `
    -ErrorAction Continue
```

---

## Option 1: Test with LocalStack (Free AWS Emulation)

### Fix LocalStack and Test Fully

1. **Stop current application:**
```powershell
# Find the Maven process
Get-Process -Name "java" | Where-Object {$_.Path -like "*maven*"} | Stop-Process -Force
```

2. **Remove LocalStack volume:**
```powershell
docker-compose down -v
docker volume rm awsmicroservice_localstack-data
```

3. **Modify docker-compose.yml to fix LocalStack issue:**
```powershell
# I'll update the docker-compose.yml for you
```

4. **Start with docker-compose:**
```powershell
docker-compose up --build
```

---

## Option 2: Test with In-Memory Mock (Fastest for Local Testing)

I can create a mock implementation that stores data in memory instead of DynamoDB. This is perfect for local testing without any AWS dependencies.

**Would you like me to:**
- **A)** Create an in-memory mock repository for testing?
- **B)** Fix the LocalStack setup to test with full AWS emulation?
- **C)** Both (mock for quick tests, LocalStack for full testing)?

---

## Option 3: Unit Tests (No Database Required)

Test the business logic without external dependencies:

```powershell
# Run all tests
mvn test

# Run specific test class
mvn test -Dtest=ProductServiceTest

# Run with detailed output
mvn test -X
```

---

## Current Limitations Without Database

| Operation | Status | Reason |
|-----------|--------|--------|
| GET /actuator/health | ✅ Works | No DB required |
| GET /actuator/info | ✅ Works | No DB required |
| GET /api/products | ❌ Fails | Needs DynamoDB |
| GET /api/products/{id} | ❌ Fails | Needs DynamoDB |
| POST /api/products | ❌ Fails | Needs DynamoDB |
| PUT /api/products/{id} | ❌ Fails | Needs DynamoDB |
| DELETE /api/products/{id} | ❌ Fails | Needs DynamoDB |
| Request Validation | ✅ Works | Spring validation |
| Error Handling | ✅ Works | Exception handlers |

---

## Quick Decision Guide

**Choose based on your goal:**

### Just want to see it work quickly?
→ **Choose Option 2** (In-Memory Mock) - I'll create it in 2 minutes

### Want to test with real AWS services locally?
→ **Choose Option 1** (Fix LocalStack) - Takes 5-10 minutes to set up

### Want to test business logic only?
→ **Choose Option 3** (Unit Tests) - Run `mvn test` now

### Want to deploy to real AWS?
→ Follow DEPLOYMENT.md (costs ~$0.50-$2/day)

---

## Recommended Testing Flow

```
1. Unit Tests (mvn test)          → Test business logic
   ↓
2. In-Memory Mock (Option 2)      → Test API endpoints quickly
   ↓
3. LocalStack (Option 1)          → Test with AWS emulation
   ↓
4. AWS Dev Environment            → Test with real AWS (costs money)
   ↓
5. AWS Production                 → Deploy live API
```

---

## What Would You Like To Do?

**Tell me:**
1. **"Create mock"** - I'll create in-memory implementation for instant testing
2. **"Fix LocalStack"** - I'll fix the docker-compose issue
3. **"Run tests"** - I'll run the unit tests
4. **"Show me errors"** - I'll try API calls and show you the errors
5. **"Deploy to AWS"** - I'll guide you through AWS deployment

**Your application is healthy and ready for testing!** 🚀
