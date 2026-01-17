# Quick Start Script for AWS Microservice
# Run this script to quickly setup and run the project locally

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AWS Microservice - Quick Start" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Check Java
try {
    $javaVersion = java -version 2>&1 | Select-String "version" | Out-String
    if ($javaVersion -match "17") {
        Write-Host "✓ Java 17 found" -ForegroundColor Green
    } else {
        Write-Host "✗ Java 17 not found. Please install JDK 17" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ Java not found. Please install JDK 17" -ForegroundColor Red
    exit 1
}

# Check Maven
try {
    $mvnVersion = mvn -version 2>&1 | Select-String "Apache Maven" | Out-String
    Write-Host "✓ Maven found" -ForegroundColor Green
} catch {
    Write-Host "✗ Maven not found. Please install Maven" -ForegroundColor Red
    exit 1
}

# Check Docker
try {
    docker --version | Out-Null
    Write-Host "✓ Docker found" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker not found. Please install Docker Desktop" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "All prerequisites met!" -ForegroundColor Green
Write-Host ""

# Ask user what they want to do
Write-Host "What would you like to do?" -ForegroundColor Cyan
Write-Host "1. Run with Docker Compose (Recommended)" -ForegroundColor White
Write-Host "2. Build and Run Spring Boot directly" -ForegroundColor White
Write-Host "3. Build Docker image only" -ForegroundColor White
Write-Host "4. Run tests" -ForegroundColor White
Write-Host "5. Exit" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Enter your choice (1-5)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Starting with Docker Compose..." -ForegroundColor Yellow
        Write-Host ""
        
        # Check if docker-compose.yml exists
        if (Test-Path "docker-compose.yml") {
            docker-compose up --build
        } else {
            Write-Host "✗ docker-compose.yml not found" -ForegroundColor Red
            exit 1
        }
    }
    
    "2" {
        Write-Host ""
        Write-Host "Building Spring Boot application..." -ForegroundColor Yellow
        Write-Host ""
        
        # Build
        mvn clean package -DskipTests
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "✓ Build successful!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Starting Spring Boot application..." -ForegroundColor Yellow
            Write-Host ""
            
            # Run with local profile
            mvn spring-boot:run -Dspring-boot.run.profiles=local
        } else {
            Write-Host "✗ Build failed" -ForegroundColor Red
            exit 1
        }
    }
    
    "3" {
        Write-Host ""
        Write-Host "Building Docker image..." -ForegroundColor Yellow
        Write-Host ""
        
        # Build JAR first
        mvn clean package -DskipTests
        
        if ($LASTEXITCODE -eq 0) {
            # Build Docker image
            docker build -t aws-microservice:latest .
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host ""
                Write-Host "✓ Docker image built successfully!" -ForegroundColor Green
                Write-Host ""
                Write-Host "To run the image:" -ForegroundColor Cyan
                Write-Host "docker run -p 8080:8080 aws-microservice:latest" -ForegroundColor White
            } else {
                Write-Host "✗ Docker build failed" -ForegroundColor Red
                exit 1
            }
        } else {
            Write-Host "✗ Maven build failed" -ForegroundColor Red
            exit 1
        }
    }
    
    "4" {
        Write-Host ""
        Write-Host "Running tests..." -ForegroundColor Yellow
        Write-Host ""
        
        mvn test
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "✓ All tests passed!" -ForegroundColor Green
        } else {
            Write-Host "✗ Tests failed" -ForegroundColor Red
            exit 1
        }
    }
    
    "5" {
        Write-Host "Goodbye!" -ForegroundColor Cyan
        exit 0
    }
    
    default {
        Write-Host "Invalid choice" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Application Information" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "API URL: http://localhost:8080" -ForegroundColor White
Write-Host "Health Check: http://localhost:8080/actuator/health" -ForegroundColor White
Write-Host "API Endpoints: http://localhost:8080/api/products" -ForegroundColor White
Write-Host ""
Write-Host "Press Ctrl+C to stop the application" -ForegroundColor Yellow
Write-Host ""
