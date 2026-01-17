# Test Product API Endpoints

# Health Check
curl -X GET http://localhost:8080/actuator/health

# Create Product
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 999.99,
    "stock": 50,
    "category": "Electronics",
    "imageUrl": "https://example.com/laptop.jpg"
  }'

# Get All Products
curl -X GET http://localhost:8080/api/products

# Get Product by ID (replace with actual ID)
curl -X GET http://localhost:8080/api/products/{product-id}

# Update Product (replace with actual ID)
curl -X PUT http://localhost:8080/api/products/{product-id} \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Gaming Laptop",
    "description": "High-performance gaming laptop",
    "price": 1299.99,
    "stock": 30,
    "category": "Electronics",
    "imageUrl": "https://example.com/gaming-laptop.jpg"
  }'

# Delete Product (replace with actual ID)
curl -X DELETE http://localhost:8080/api/products/{product-id}
