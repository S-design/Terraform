output "domain_name" {
  description = "The domain name of the distribution"
  value       = aws_cloudfront_distribution.distribution.domain_name
}

output "id" {
  description = "The ID of the distribution"
  value       = aws_cloudfront_distribution.distribution.id
}

# TODO: Add apigw_origin_domain output

output "apigw_origin_domain" {
  description = "The DNS of api gw behind the cloudfront"
  value       = local.apigw_origin_domain
}