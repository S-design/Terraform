variable "source_directory" {
  description = "Path to the source directory containing files to deploy"
  type        = string
}

variable "destination_bucket" {
  description = "Name of the destination S3 bucket"
  type        = string
}
