# Lambda Package Script for Windows
# Run this to package the Lambda function

# Change to lambda directory
Set-Location lambda

# Install dependencies
pip install -r requirements.txt -t .

# Create zip file
Compress-Archive -Path index.py,boto3* -DestinationPath lambda.zip -Force

# Move to terraform lambda module
Move-Item -Path lambda.zip -Destination ..\terraform\modules\lambda\ -Force

Write-Host "Lambda function packaged successfully!"
