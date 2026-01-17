# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}

# DynamoDB Module
module "dynamodb" {
  source = "./modules/dynamodb"

  project_name = var.project_name
  environment  = var.environment
  table_name   = "Products"
}

# S3 Module
module "s3" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
  bucket_name  = "${var.project_name}-images-${var.environment}"
}

# SNS Module
module "sns" {
  source = "./modules/sns"

  project_name = var.project_name
  environment  = var.environment
  topic_name   = "product-events"
}

# SQS Module
module "sqs" {
  source = "./modules/sqs"

  project_name = var.project_name
  environment  = var.environment
  queue_name   = "product-queue"
  sns_topic_arn = module.sns.topic_arn
}

# Lambda Module
module "lambda" {
  source = "./modules/lambda"

  project_name      = var.project_name
  environment       = var.environment
  function_name     = "product-processor"
  sqs_queue_arn     = module.sqs.queue_arn
  dynamodb_table_arn = module.dynamodb.table_arn
}

# API Gateway Module
module "api_gateway" {
  source = "./modules/api-gateway"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  project_name       = var.project_name
  environment        = var.environment
  dynamodb_table_arn = module.dynamodb.table_arn
  s3_bucket_arn      = module.s3.bucket_arn
  sns_topic_arn      = module.sns.topic_arn
  sqs_queue_arn      = module.sqs.queue_arn
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids
  task_role_arn      = module.iam.ecs_task_role_arn
  execution_role_arn = module.iam.ecs_execution_role_arn
}

# EKS Module (Optional)
# Uncomment if you want to use EKS
# module "eks" {
#   source = "./modules/eks"
#
#   project_name       = var.project_name
#   environment        = var.environment
#   vpc_id             = module.vpc.vpc_id
#   private_subnet_ids = module.vpc.private_subnet_ids
# }
