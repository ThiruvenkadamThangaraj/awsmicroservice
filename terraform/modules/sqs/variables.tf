variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "queue_name" {
  description = "SQS queue name"
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for subscription"
  type        = string
}
