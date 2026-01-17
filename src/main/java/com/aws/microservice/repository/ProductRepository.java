package com.aws.microservice.repository;

import com.aws.microservice.model.Product;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Repository;
import software.amazon.awssdk.enhanced.dynamodb.DynamoDbEnhancedClient;
import software.amazon.awssdk.enhanced.dynamodb.DynamoDbTable;
import software.amazon.awssdk.enhanced.dynamodb.Key;
import software.amazon.awssdk.enhanced.dynamodb.TableSchema;
import software.amazon.awssdk.enhanced.dynamodb.model.PageIterable;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Repository
@RequiredArgsConstructor
@Slf4j
public class ProductRepository {

    private final DynamoDbEnhancedClient dynamoDbEnhancedClient;

    @Value("${aws.dynamodb.table-name:Products}")
    private String tableName;

    private DynamoDbTable<Product> getTable() {
        return dynamoDbEnhancedClient.table(tableName, TableSchema.fromBean(Product.class));
    }

    public Product save(Product product) {
        log.info("Saving product: {}", product.getId());
        getTable().putItem(product);
        return product;
    }

    public Optional<Product> findById(String id) {
        log.info("Finding product by id: {}", id);
        Key key = Key.builder()
                .partitionValue(id)
                .build();
        Product product = getTable().getItem(key);
        return Optional.ofNullable(product);
    }

    public List<Product> findAll() {
        log.info("Finding all products");
        PageIterable<Product> pages = getTable().scan();
        return pages.items().stream().collect(Collectors.toList());
    }

    public void delete(String id) {
        log.info("Deleting product: {}", id);
        Key key = Key.builder()
                .partitionValue(id)
                .build();
        getTable().deleteItem(key);
    }

    public boolean existsById(String id) {
        return findById(id).isPresent();
    }
}
