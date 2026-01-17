variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "topic_name" {
  description = "SNS topic name"
  type        = string
}

variable "sqs_queue_arn" {
  description = "SQS queue ARN for subscription"
  type        = string
  default     = ""
}
