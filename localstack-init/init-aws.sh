#!/bin/bash

awslocal dynamodb create-table \
    --table-name Products \
    --attribute-definitions \
        AttributeName=id,AttributeType=S \
        AttributeName=category,AttributeType=S \
    --key-schema \
        AttributeName=id,KeyType=HASH \
    --global-secondary-indexes \
        "[
            {
                \"IndexName\": \"CategoryIndex\",
                \"KeySchema\": [{\"AttributeName\":\"category\",\"KeyType\":\"HASH\"}],
                \"Projection\":{\"ProjectionType\":\"ALL\"}
            }
        ]" \
    --billing-mode PAY_PER_REQUEST

awslocal s3 mb s3://microservice-images

awslocal sns create-topic --name product-events

awslocal sqs create-queue --queue-name product-queue

echo "LocalStack initialization complete!"
