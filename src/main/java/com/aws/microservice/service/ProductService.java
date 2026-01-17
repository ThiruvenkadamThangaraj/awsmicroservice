package com.aws.microservice.service;

import com.aws.microservice.dto.ProductRequest;
import com.aws.microservice.dto.ProductResponse;
import com.aws.microservice.exception.ResourceNotFoundException;
import com.aws.microservice.model.Product;
import com.aws.microservice.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.sns.SnsClient;
import software.amazon.awssdk.services.sns.model.PublishRequest;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ProductService {

    private final ProductRepository productRepository;
    private final SnsClient snsClient;

    public ProductResponse createProduct(ProductRequest request) {
        log.info("Creating product: {}", request.getName());

        Product product = Product.builder()
                .id(UUID.randomUUID().toString())
                .name(request.getName())
                .description(request.getDescription())
                .price(request.getPrice())
                .stock(request.getStock())
                .category(request.getCategory())
                .imageUrl(request.getImageUrl())
                .createdAt(Instant.now())
                .updatedAt(Instant.now())
                .build();

        Product savedProduct = productRepository.save(product);

        // Publish SNS notification (optional)
        publishProductEvent("ProductCreated", savedProduct.getId());

        return mapToResponse(savedProduct);
    }

    public ProductResponse getProduct(String id) {
        log.info("Getting product: {}", id);
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));
        return mapToResponse(product);
    }

    public List<ProductResponse> getAllProducts() {
        log.info("Getting all products");
        return productRepository.findAll().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public ProductResponse updateProduct(String id, ProductRequest request) {
        log.info("Updating product: {}", id);

        Product existingProduct = productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        existingProduct.setName(request.getName());
        existingProduct.setDescription(request.getDescription());
        existingProduct.setPrice(request.getPrice());
        existingProduct.setStock(request.getStock());
        existingProduct.setCategory(request.getCategory());
        existingProduct.setImageUrl(request.getImageUrl());
        existingProduct.setUpdatedAt(Instant.now());

        Product updatedProduct = productRepository.save(existingProduct);

        // Publish SNS notification
        publishProductEvent("ProductUpdated", updatedProduct.getId());

        return mapToResponse(updatedProduct);
    }

    public void deleteProduct(String id) {
        log.info("Deleting product: {}", id);

        if (!productRepository.existsById(id)) {
            throw new ResourceNotFoundException("Product not found with id: " + id);
        }

        productRepository.delete(id);

        // Publish SNS notification
        publishProductEvent("ProductDeleted", id);
    }

    private void publishProductEvent(String eventType, String productId) {
        try {
            // Note: In production, you would use actual SNS topic ARN
            String message = String.format("{\"eventType\":\"%s\",\"productId\":\"%s\"}", eventType, productId);
            log.info("Publishing SNS notification: {}", message);
            
            // Uncomment when SNS topic is created
            // PublishRequest publishRequest = PublishRequest.builder()
            //         .topicArn("arn:aws:sns:region:account:product-events")
            //         .message(message)
            //         .build();
            // snsClient.publish(publishRequest);
        } catch (Exception e) {
            log.error("Error publishing SNS notification", e);
            // Don't fail the operation if notification fails
        }
    }

    private ProductResponse mapToResponse(Product product) {
        return ProductResponse.builder()
                .id(product.getId())
                .name(product.getName())
                .description(product.getDescription())
                .price(product.getPrice())
                .stock(product.getStock())
                .category(product.getCategory())
                .imageUrl(product.getImageUrl())
                .createdAt(product.getCreatedAt())
                .updatedAt(product.getUpdatedAt())
                .build();
    }
}
