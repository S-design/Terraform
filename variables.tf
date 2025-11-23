variable "gigs_stack_name" {
  description = "Individual stack prefix for tagging resources. e.g. 'RoryG Gigs'"
  type        = string
}

variable "academy_root_domain" {
  description = "Root domain for Route53 DNS"
  type        = string
  default     = "dso.astraappivate.co.uk"
}

variable "aws_region" {
  description = "The AWS region to use for creating resources"
  type        = string
  default     = "eu-west-2"
}

variable "aws_cert_region" {
  description = "The AWS region where SSL certificates are managed"
  type        = string
  default     = "us-east-1"
}
