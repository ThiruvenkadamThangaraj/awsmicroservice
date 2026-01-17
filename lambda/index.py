import json
import boto3
import os
from datetime import datetime

# Initialize AWS clients
dynamodb = boto3.resource('dynamodb')
table_name = os.environ.get('DYNAMODB_TABLE', 'Products')
table = dynamodb.Table(table_name)

def handler(event, context):
    """
    Lambda function to process SQS messages from product events
    """
    print(f"Received event: {json.dumps(event)}")
    
    # Process each SQS message
    for record in event['Records']:
        try:
            # Parse message body
            message = json.loads(record['body'])
            print(f"Processing message: {json.dumps(message)}")
            
            # Extract event data
            event_type = message.get('eventType')
            product_id = message.get('productId')
            
            if event_type == 'ProductCreated':
                handle_product_created(product_id)
            elif event_type == 'ProductUpdated':
                handle_product_updated(product_id)
            elif event_type == 'ProductDeleted':
                handle_product_deleted(product_id)
            else:
                print(f"Unknown event type: {event_type}")
            
        except Exception as e:
            print(f"Error processing message: {str(e)}")
            # In production, you might want to send to DLQ
            raise e
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': f'Processed {len(event["Records"])} messages'
        })
    }

def handle_product_created(product_id):
    """Handle product created event"""
    print(f"Processing ProductCreated event for product: {product_id}")
    
    # Example: Add analytics or notification logic
    # You can query DynamoDB, send notifications, etc.
    try:
        response = table.get_item(Key={'id': product_id})
        if 'Item' in response:
            product = response['Item']
            print(f"Product details: {json.dumps(product, default=str)}")
            
            # Add your business logic here
            # e.g., send welcome email, update analytics, etc.
            
    except Exception as e:
        print(f"Error handling ProductCreated: {str(e)}")
        raise e

def handle_product_updated(product_id):
    """Handle product updated event"""
    print(f"Processing ProductUpdated event for product: {product_id}")
    
    # Example: Track product changes, update search index, etc.
    try:
        response = table.get_item(Key={'id': product_id})
        if 'Item' in response:
            product = response['Item']
            print(f"Updated product: {json.dumps(product, default=str)}")
            
            # Add your business logic here
            # e.g., update search index, notify subscribers, etc.
            
    except Exception as e:
        print(f"Error handling ProductUpdated: {str(e)}")
        raise e

def handle_product_deleted(product_id):
    """Handle product deleted event"""
    print(f"Processing ProductDeleted event for product: {product_id}")
    
    # Example: Clean up related resources
    # Add your cleanup logic here
    # e.g., remove from search index, archive data, etc.
