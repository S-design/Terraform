data "aws_cloudfront_cache_policy" "default_caching_policy" {
  name = var.default_cache_policy # e.g. "Managed-Caching[Optimized|Disabled]"
}

locals {
  default_origin_id = "${var.origin_id}-default"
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

  default_cache_behavior {
    target_origin_id         = local.default_origin_id
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD"]
    cached_methods           = ["GET", "HEAD"]
    compress                 = true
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

  # -- default origin --
  origin {
    origin_id   = local.default_origin_id # logical name -> default origin for s3 bucket
    domain_name = var.origin_domain_name  # in S3

    s3_origin_config {
      origin_access_identity = var.origin_access_identity_path
    }
  }

  web_acl_id = null

  tags = var.tags
}
