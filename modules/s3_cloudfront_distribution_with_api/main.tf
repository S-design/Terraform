data "aws_cloudfront_cache_policy" "default_caching_policy" {
  name = var.default_cache_policy # e.g. "Managed-Caching[Optimized|Disabled]"
}

# TODO: Add api_caching_policy data attribute here

data "aws_cloudfront_cache_policy" "api_caching_policy" {
  name = var.api_cache_policy # e.g. "Managed-Caching[Optimized|Disabled]"
}


locals {
  default_origin_id = "${var.origin_id}-default"
  # TODO: Add apigw_origin_id and apigw_origin_domain local here
  apigw_origin_id     = "${var.origin_id}-apigw"
  apigw_origin_domain = replace(var.apigw_stage_invoke_url, "/^https?://([^/]*).*/", "$1") # e.g. "a1b2c3.execute-api.eu-west-1.amazonaws.com" from "https://w.x.y.z.com/api"
}

resource "aws_cloudfront_distribution" "distribution" {
  enabled             = true
  price_class         = "PriceClass_100"
  default_root_object = var.default_root_object
  comment             = var.distribution_name

  viewer_certificate {
    acm_certificate_arn      = var.acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["GB"] # see https://www.iso.org/obp/ui/#iso:code:3166:GB
    }
  }

  aliases = var.aliases

  # -- default origin s3 --
  default_cache_behavior {
    target_origin_id       = local.default_origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    cache_policy_id          = data.aws_cloudfront_cache_policy.default_caching_policy.id
    origin_request_policy_id = var.origin_request_policy_id != null ? var.origin_request_policy_id : null

    dynamic "function_association" {
      for_each = var.function_associations != null ? var.function_associations : []
      content {
        event_type   = function_association.value.event_type
        function_arn = function_association.value.function_arn
      }
    }
  }

  # -- default origin s3 --
  origin {
    origin_id   = local.default_origin_id # logical name -> default origin for s3 bucket
    domain_name = var.origin_domain_name  # in S3

    s3_origin_config {
      origin_access_identity = var.origin_access_identity_path
    }
  }

  # TODO: Add "/api/" behavior to forward to the API Gateway


  origin {
    origin_id   = local.apigw_origin_id     # logical name -> to be the ordered_cache_behavior origin
    domain_name = local.apigw_origin_domain # e.g. "a1b2c3.execute-api.eu-west-1.amazonaws.com"
    # origin_path = "/" # map exactly what the client calls into the apigw with no adjustment

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # -- Add "/api/" behavior to forward to the API Gateway --
  ordered_cache_behavior {
    path_pattern             = "/${var.api_path_name}/*"                                    # e.g. "/api/*" - not hard coded as it much match what the stage expects
    allowed_methods          = ["HEAD", "DELETE", "POST", "GET", "OPTIONS", "PUT", "PATCH"] # only a few fixed sets are supported, we can't take out specific ones we don't need e.g. "DELETE" & "PUT" & "PATCH"
    cached_methods           = ["HEAD", "GET", "OPTIONS"]                                   # mandatory, you can't put in none e.g. "[]"
    target_origin_id         = local.apigw_origin_id                                        # to match the apigw origin
    cache_policy_id          = data.aws_cloudfront_cache_policy.api_caching_policy.id
    origin_request_policy_id = var.origin_request_policy_id != null ? var.origin_request_policy_id : null

    default_ttl            = 0 # do not cache api calls
    min_ttl                = 0 # do not cache api calls
    max_ttl                = 0 # do not cache api calls
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  web_acl_id = null

  tags = var.tags
}


