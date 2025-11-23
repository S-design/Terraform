variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the S3 bucket"
  type        = map(string)
}

variable "oai_arn" {
  description = "The ARN of the CloudFront Origin Access Identity (OAI) to grant access to the bucket"
  type        = string
  default     = null
}
