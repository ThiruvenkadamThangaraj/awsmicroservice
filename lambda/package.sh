#!/bin/bash

# Package Lambda function
cd lambda
pip install -r requirements.txt -t .
zip -r lambda.zip index.py boto3*

# Move to terraform lambda module
mv lambda.zip ../terraform/modules/lambda/

echo "Lambda function packaged successfully!"
