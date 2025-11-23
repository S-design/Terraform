# *** client / frontend ***********************************************************

output "gigs_stack_name" {
  description = "The stack name"
  value       = var.gigs_stack_name
}

output "academy_sub_domain" {
  description = "The sub domain derived from gigs_stack_name"
  value       = local.academy_sub_domain
}

output "flyers_bucket_name" {
  description = "Name of the Flyers Hosting S3 bucket"
  value       = module.flyers_bucket.name
}

output "client_bucket_name" {
  description = "Name of the Client Hosting S3 bucket"
  value       = module.client_bucket.name
}

output "flyers_distribution_id" {
  description = "ID of the Flyers CloudFront distribution"
  value       = module.flyers_distribution.id
}

# TODO: update client_distribution_id output
output "client_distribution_id" {
  description = "ID of the Client CloudFront distribution"
  value       = module.client_distribution_with_api.id
}

output "flyers_distribution_dns" {
  description = "Domain name of the Flyers CloudFront distribution"
  value       = module.flyers_distribution.domain_name
}

output "flyers_sample_dns" {
  description = "Sample PDF URL in the Flyers Hosting S3 bucket via CloudFront"
  value       = "https://${module.flyers_distribution.domain_name}/gig-001-flyer.pdf"
}

output "flyers_url" {
  description = "URL of the Flyers site"
  value       = "https://${aws_route53_record.flyers_record.fqdn}"
}
output "flyers_example_url" {
  description = "Sample PDF URL using custom domain"
  value       = "https://${aws_route53_record.flyers_record.fqdn}/gig-001-flyer.pdf"
}

output "client_url" {
  description = "URL of the Client site"
  value       = "https://${aws_route53_record.client_record.fqdn}"
}

# *** api details **********************************************************
# TODO: Add raw urls
output "raw_api_stage_url" {
  description = "The raw https invocation url for the rest api stage"
  value       = aws_api_gateway_stage.gigs_rest_api_stage.invoke_url
}

output "healthcheck_raw_api_url" {
  description = "Raw URL of the Rest API"
  value       = "${aws_api_gateway_stage.gigs_rest_api_stage.invoke_url}/healthcheck"
}
# TODO: Add pretty api urls

output "pretty_api_url" {
  description = "Pretty URL of the Rest API"
  value       = "https://${aws_route53_record.client_record.fqdn}/${local.api_stage_name}"
}

output "healthcheck_pretty_api_url" {
  description = "Pretty URL of the Rest API"
  value       = "https://${aws_route53_record.client_record.fqdn}/${local.api_stage_name}/healthcheck"
}


