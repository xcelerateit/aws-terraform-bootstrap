variable "aws_provider_version" {
  description = "AWS provider version constraint."
  type        = string
  default     = "~> 6.33.0"
}

variable "region" {
  description = "AWS region for the provider and resources"
  type        = string
  default     = "ap-southeast-2"
}

variable "env" {
  description = "Environment name"
  type        = string
  default     = "prd"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "x"
}

variable "state_bucket_name" {
  description = "Name of the S3 bucket for Terraform state"
  type        = string
  default     = "terraform-state"
}

variable "locks_table_name" {
  description = "Name of the DynamoDB table for Terraform state locking"
  type        = string
  default     = "terraform-state-locks"
}
