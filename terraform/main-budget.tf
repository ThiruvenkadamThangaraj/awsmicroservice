# Cost-Optimized Terraform for $5 Budget
# This configuration avoids expensive services

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "AWS Microservice"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Budget      = "5USD"
    }
  }
}

# FREE Services Only - No Cost
module "dynamodb" {
  source = "./modules/dynamodb"

  project_name = var.project_name
  environment  = var.environment
  table_name   = "Products"
}

module "s3" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
  bucket_name  = "${var.project_name}-images-${var.environment}"
}

module "sns" {
  source = "./modules/sns"

  project_name = var.project_name
  environment  = var.environment
  topic_name   = "product-events"
}

module "sqs" {
  source = "./modules/sqs"

  project_name  = var.project_name
  environment   = var.environment
  queue_name    = "product-queue"
  sns_topic_arn = module.sns.topic_arn
}

module "lambda" {
  source = "./modules/lambda"

  project_name       = var.project_name
  environment        = var.environment
  function_name      = "product-processor"
  sqs_queue_arn      = module.sqs.queue_arn
  dynamodb_table_arn = module.dynamodb.table_arn
}

# EXPENSIVE Services - Comment out to save money!
# Uncomment these ONLY if you want to spend $1.50/day on ECS

# module "vpc" {
#   source = "./modules/vpc"
#
#   project_name       = var.project_name
#   environment        = var.environment
#   vpc_cidr           = var.vpc_cidr
#   availability_zones = var.availability_zones
# }

# module "iam" {
#   source = "./modules/iam"
#
#   project_name       = var.project_name
#   environment        = var.environment
#   dynamodb_table_arn = module.dynamodb.table_arn
#   s3_bucket_arn      = module.s3.bucket_arn
#   sns_topic_arn      = module.sns.topic_arn
#   sqs_queue_arn      = module.sqs.queue_arn
# }

# module "ecs" {
#   source = "./modules/ecs"
#
#   project_name       = var.project_name
#   environment        = var.environment
#   vpc_id             = module.vpc.vpc_id
#   private_subnet_ids = module.vpc.private_subnet_ids
#   public_subnet_ids  = module.vpc.public_subnet_ids
#   task_role_arn      = module.iam.ecs_task_role_arn
#   execution_role_arn = module.iam.ecs_execution_role_arn
# }

# DON'T DEPLOY THIS - Too Expensive!
# module "eks" {
#   source = "./modules/eks"
#   # EKS costs $72/month - Don't use for learning!
# }

# DON'T DEPLOY THIS - Too Expensive!
# module "api_gateway" {
#   source = "./modules/api-gateway"
#   # Use ALB instead if needed
# }
