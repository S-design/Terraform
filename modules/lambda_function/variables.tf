variable "node_version" {
  description = "Version of Node JS runtime to use"
  type        = string
  default     = "nodejs22.x"
}

variable "timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 30
}

variable "package_path" {
  description = "Location of the packaged lambda zip file"
  type        = string
  // Zip file path:
  // - You can't use variables like ${path.root} in here, which would be more reliable
  // - This is relative to root module folder (not this child module folder)
  default     = "./build/lambda-package.zip"
}

variable "name" {
  description = "Root name of the function e.g. 'put-gig'"
  type        = string
}

variable "handler" {
  description = "Handler file and function name e.g. 'utility-code.myLambdaHandler'"
  type        = string
}

variable "academy_sub_domain" {
  description = "Root domain e.g. 'infini-gigs-ts'"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the lambda"
  type        = map(string)
}

variable "env_vars" {
  description = "Environment variables for the lambda"
  type        = map(string)
}

