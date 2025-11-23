output "domain_name" {
  description = "The domain name of the distribution"
  value       = aws_cloudfront_distribution.distribution.domain_name
}

output "id" {
  description = "The ID of the distribution"
  value       = aws_cloudfront_distribution.distribution.id
}
