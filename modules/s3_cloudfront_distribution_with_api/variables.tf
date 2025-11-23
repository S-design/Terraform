variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for the Cloudfront distribution"
  type        = string
}

variable "aliases" {
  description = "Alternate domain name (CNAME) for the Cloudfront distribution"
  type        = list(string)
}

variable "default_root_object" {
  description = "Default root object for the Cloudfront distribution"
  type        = string
  default     = "index.html"
}

variable "distribution_name" {
  description = "Name of the Cloudfront distribution"
  type        = string
}

variable "function_associations" {
  description = "Optional list of function associations for the Cloudfront distribution"
  type = list(object({
    event_type   = string
    function_arn = string
  }))
  default = null
}

variable "origin_access_identity_path" {
  description = "Path of the origin access identity for the Cloudfront distribution"
  type        = string
}

variable "origin_domain_name" {
  description = "Domain name of the origin for the Cloudfront distribution"
  type        = string
}

variable "origin_id" {
  description = "ID of origin for the Cloudfront distribution"
  type        = string
}

variable "origin_request_policy_id" {
  description = "Optional CloudFront origin request policy ID"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to the Cloudfront distribution"
  type        = map(string)
}

variable "default_cache_policy" {
  description = "Name of an AWS defined caching policy, e.g. Managed-CachingOptimized or Managed-CachingDisabled"
  type        = string
  default     = "Managed-CachingOptimized"
}

# TODO: Add api_cache_policy and extra settings here


variable "api_cache_policy" {
  description = "Name of an AWS defined caching policy, e.g. Managed-CachingOptimized or Managed-CachingDisabled"
  type        = string
  default     = "Managed-CachingDisabled"
}

# *** extra for adding forwarding of api calls to api gateway **************************

variable "apigw_stage_invoke_url" {
  # e.g. "https://w.x.y.z.com/api"
  description = "The invoke url full dns for the API Gateway to attach for routing api calls"
  type        = string
}

variable "api_path_name" {
  description = "The path the api is on, e.g. 'api' to match the stage. Wil be used with wildcards e.g. '/api/*'"
  type        = string
}
