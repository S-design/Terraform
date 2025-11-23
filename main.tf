locals {
  tags = {
    Name    = trimspace(var.gigs_stack_name) // e.g. 'RoryG Gigs'
    Academy = trimspace(var.academy_root_domain)
  }

  gigs_stack_name_lower = lower(var.gigs_stack_name)                     // e.g. 'roryg gigs'
  academy_sub_domain    = replace(local.gigs_stack_name_lower, " ", "-") // e.g. 'roryg-gigs'

  flyers_folder_name         = "../gig-flyers"
  client_folder_name         = "../client/build"
  full_domain                = "${local.academy_sub_domain}.${var.academy_root_domain}"
  flyer_domain               = "flyers-${local.full_domain}"
  flyers_distribution_origin = "${local.academy_sub_domain}-flyers-distribution-origin"
  client_distribution_origin = "${local.academy_sub_domain}-client-distribution-origin"

  api_stage_name = "api" # to make a url like https://mydomain/api/
}

# *** client / frontend delivery *******************************************************

data "aws_acm_certificate" "certificate" {
  provider = aws.virginia
  domain   = var.academy_root_domain
  statuses = ["ISSUED"]
}

data "aws_route53_zone" "zone" {
  name = var.academy_root_domain
}

resource "aws_cloudfront_origin_access_identity" "flyers_distribution_oai" {
  comment = "${local.academy_sub_domain} OAI for flyers distribution"
}

resource "aws_cloudfront_origin_access_identity" "client_distribution_oai" {
  comment = "${local.academy_sub_domain} OAI for client distribution"
}

/**** flyers *********************************************************/

module "flyers_bucket" {
  source      = "./modules/s3_bucket"
  bucket_name = "${local.academy_sub_domain}-flyers-hosting"
  tags        = local.tags
  oai_arn     = aws_cloudfront_origin_access_identity.flyers_distribution_oai.iam_arn
}

module "flyers_bucket_deployment" {
  source             = "./modules/s3_bucket_deployment"
  source_directory   = local.flyers_folder_name
  destination_bucket = module.flyers_bucket.name
}

module "flyers_distribution" {
  source                      = "./modules/s3_cloudfront_distribution"
  default_cache_policy        = "Managed-CachingOptimized"
  distribution_name           = "${local.academy_sub_domain}-flyers"
  acm_certificate_arn         = data.aws_acm_certificate.certificate.arn
  aliases                     = [local.flyer_domain]
  origin_domain_name          = module.flyers_bucket.bucket_regional_domain_name
  origin_access_identity_path = aws_cloudfront_origin_access_identity.flyers_distribution_oai.cloudfront_access_identity_path
  origin_id                   = local.flyers_distribution_origin
  tags                        = local.tags
}

resource "aws_route53_record" "flyers_record" {
  zone_id = data.aws_route53_zone.zone.id
  name    = local.flyer_domain
  type    = "CNAME"
  ttl     = 1800
  records = [module.flyers_distribution.domain_name]
}

resource "aws_cloudfront_origin_request_policy" "request_policy" {
  name = "${local.academy_sub_domain}-request-policy"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "none"
  }

  query_strings_config {
    query_string_behavior = "all"
  }
}

resource "aws_cloudfront_function" "redirects_function" {
  name    = "${local.academy_sub_domain}-redirects-function"
  runtime = "cloudfront-js-1.0"
  code    = file("functions/redirects.js")
}

/**** client *********************************************************/

module "client_bucket" {
  source      = "./modules/s3_bucket"
  bucket_name = "${local.academy_sub_domain}-client-hosting"
  tags        = local.tags
  oai_arn     = aws_cloudfront_origin_access_identity.client_distribution_oai.iam_arn
}

module "client_bucket_deployment" {
  source             = "./modules/s3_bucket_deployment"
  source_directory   = local.client_folder_name
  destination_bucket = module.client_bucket.name
}

# TODO: Copy `client_distribution_with_api` block into exercises/terraform/main.tf
module "client_distribution_with_api" {
  source                      = "./modules/s3_cloudfront_distribution_with_api"
  default_cache_policy        = "Managed-CachingOptimized"
  api_cache_policy            = "Managed-CachingDisabled"
  apigw_stage_invoke_url      = aws_api_gateway_stage.gigs_rest_api_stage.invoke_url # e.g. "https://w.x.y.z.com/api"
  api_path_name               = local.api_stage_name                                 # e.g. "api"
  distribution_name           = "${local.academy_sub_domain}-client"
  acm_certificate_arn         = data.aws_acm_certificate.certificate.arn
  aliases                     = [local.full_domain]
  origin_domain_name          = module.client_bucket.bucket_regional_domain_name
  origin_access_identity_path = aws_cloudfront_origin_access_identity.client_distribution_oai.cloudfront_access_identity_path
  origin_id                   = local.client_distribution_origin
  origin_request_policy_id    = aws_cloudfront_origin_request_policy.request_policy.id
  tags                        = local.tags
  function_associations = [
    {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.redirects_function.arn
    }
  ]
}

# TODO: Update records attribute for api gateway
resource "aws_route53_record" "client_record" {
  zone_id = data.aws_route53_zone.zone.id
  name    = local.full_domain // the client sits on the full domain name
  type    = "CNAME"
  ttl     = 1800
  records = [module.client_distribution_with_api.domain_name]
}

# *** invalidate deployment caches *****************************************
# TODO: Update invalidations
# *** invalidate deployment caches *****************************************
module "flyers_deployment_invalidation" {
  source                     = "./modules/s3_distribution_invalidation"
  cloudfront_distribution_id = module.flyers_distribution.id
  // delay until everything else is done
  depends_on = [aws_api_gateway_stage.gigs_rest_api_stage]
}

module "client_deployment_invalidation" {
  source                     = "./modules/s3_distribution_invalidation"
  cloudfront_distribution_id = module.client_distribution_with_api.id
  // delay until everything else is done
  depends_on = [aws_api_gateway_stage.gigs_rest_api_stage]
}

/**** lambdas *********************************************************/

# --- gigs ---
module "get_gigs_lambda" {
  source             = "./modules/lambda_function"
  name               = "get-gigs"
  handler            = "aurora-lambdas.gigsGetHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

module "post_gig_lambda" {
  source             = "./modules/lambda_function"
  name               = "post-gig"
  handler            = "aurora-lambdas.gigPostHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

# -- users --
module "get_users_lambda" {
  source             = "./modules/lambda_function"
  name               = "get-users"
  handler            = "aurora-lambdas.usersGetHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

module "post_user_lambda" {
  source             = "./modules/lambda_function"
  name               = "post-user"
  handler            = "aurora-lambdas.userPostHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

# -- tickets --
module "get_tickets_lambda" {
  source             = "./modules/lambda_function"
  name               = "get-tickets"
  handler            = "aurora-lambdas.ticketsGetHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

module "post_ticket_lambda" {
  source             = "./modules/lambda_function"
  name               = "post-ticket"
  handler            = "aurora-lambdas.ticketPostHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

# TODO: add health_check_lambda

# *** api gateway with REST api config goes here ************************************
resource "aws_api_gateway_rest_api" "gigs_rest_api" {
  name        = "${local.academy_sub_domain}-rest-api"
  description = "${local.academy_sub_domain}-rest-api"
  tags        = local.tags
  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

# --- api/healthcheck root ---
resource "aws_api_gateway_resource" "healthcheck_root" {
  rest_api_id = aws_api_gateway_rest_api.gigs_rest_api.id
  parent_id   = aws_api_gateway_rest_api.gigs_rest_api.root_resource_id
  path_part   = "healthcheck" # makes url "api/healthcheck" on the stage "/api"
}


# -- rate limmiting save money prevent DDOS
resource "aws_api_gateway_usage_plan" "gigs_rest_api_usage_plan" {
  name        = "${local.academy_sub_domain}-api-dw-usage-plan"
  description = "${local.academy_sub_domain}-api-dw-usage-plan"
  tags        = local.tags

  api_stages {
    api_id = aws_api_gateway_rest_api.gigs_rest_api.id
    stage  = aws_api_gateway_stage.gigs_rest_api_stage.stage_name
  }

  # Helps block DDOS attacks
  quota_settings {
    # This is a very low value to save us £££ as this is a practice system
    limit  = 100 # total number of calls per day
    offset = 0   # must be 0 if period is Day
    period = "DAY"
  }

  # Helps block DDOS attacks
  throttle_settings {
    # This is a very low value to save us £££ as this is a practice system
    burst_limit = 5  # per second
    rate_limit  = 10 # per second
  }
}


# --- healthcheck ---
module "health_check_lambda" {
  source             = "./modules/lambda_function"
  name               = "healthcheck"
  handler            = "utility-lambdas.healthcheckGetHandler"
  tags               = local.tags
  env_vars           = {}
  academy_sub_domain = local.academy_sub_domain
}

# --- api/healthcheck GET ---
module "healthcheck_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.healthcheck_root.id
  http_method            = "GET" # makes GET api/healthcheck
  lambda_invoke_arn      = module.health_check_lambda.invoke_arn
  lambda_function_name   = module.health_check_lambda.function_name
}

# -- api/gigs root --
resource "aws_api_gateway_resource" "gigs_root" {
  rest_api_id = aws_api_gateway_rest_api.gigs_rest_api.id
  parent_id   = aws_api_gateway_rest_api.gigs_rest_api.root_resource_id
  path_part   = "gigs" # makes url "api/gigs" on the stage "/api"
}

# --- api/gigs GET ---
module "get_gigs_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.gigs_root.id
  http_method            = "GET" # makes GET api/gigs
  lambda_invoke_arn      = module.get_gigs_lambda.invoke_arn
  lambda_function_name   = module.get_gigs_lambda.function_name
}

# --- api/gigs POST ---
module "post_gig_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.gigs_root.id
  http_method            = "POST" # makes POST api/gigs
  lambda_invoke_arn      = module.post_gig_lambda.invoke_arn
  lambda_function_name   = module.post_gig_lambda.function_name
}


# --- api/tickets root ---
resource "aws_api_gateway_resource" "tickets_root" {
  rest_api_id = aws_api_gateway_rest_api.gigs_rest_api.id
  parent_id   = aws_api_gateway_rest_api.gigs_rest_api.root_resource_id
  path_part   = "tickets" # makes url "api/tickets" on the stage "/api"
}

# --- api/tickets GET ---
module "get_tickets_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.tickets_root.id
  http_method            = "GET" # makes GET api/tickets
  lambda_invoke_arn      = module.get_tickets_lambda.invoke_arn
  lambda_function_name   = module.get_tickets_lambda.function_name
}

# --- api/tickets POST ---
module "post_ticket_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.tickets_root.id
  http_method            = "POST" # makes POST api/tickets
  lambda_invoke_arn      = module.post_ticket_lambda.invoke_arn
  lambda_function_name   = module.post_ticket_lambda.function_name
}

# --- api/users root ---
resource "aws_api_gateway_resource" "users_root" {
  rest_api_id = aws_api_gateway_rest_api.gigs_rest_api.id
  parent_id   = aws_api_gateway_rest_api.gigs_rest_api.root_resource_id
  path_part   = "users" # makes url "api/users" on the stage "/api"
}

# --- api/users GET ---
module "get_users_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.users_root.id
  http_method            = "GET" # makes GET api/users
  lambda_invoke_arn      = module.get_users_lambda.invoke_arn
  lambda_function_name   = module.get_users_lambda.function_name
}

# --- api/users POST ---
module "post_user_lambda_integration" {
  source                 = "./modules/api_gateway_lambda_integration"
  rest_api_id            = aws_api_gateway_rest_api.gigs_rest_api.id
  rest_api_execution_arn = aws_api_gateway_rest_api.gigs_rest_api.execution_arn
  gateway_resource_id    = aws_api_gateway_resource.users_root.id
  http_method            = "POST" # makes POST api/users
  lambda_invoke_arn      = module.post_user_lambda.invoke_arn
  lambda_function_name   = module.post_user_lambda.function_name
}


# --- deployment ---
resource "aws_api_gateway_deployment" "gigs_rest_api_deployment" {
  description = "${local.academy_sub_domain}-deployment"
  rest_api_id = aws_api_gateway_rest_api.gigs_rest_api.id


  depends_on = [
    module.healthcheck_lambda_integration,
    module.get_gigs_lambda_integration,
    module.post_gig_lambda_integration,
    module.get_tickets_lambda_integration,
    module.post_ticket_lambda_integration,
    module.get_users_lambda_integration,
    module.post_user_lambda_integration
  ]

  lifecycle {
    create_before_destroy = true # make a new deployment, before pointing the stage at the new one
  }

  # we could also set this to always redeploy, but that gets a bit messy (and is not the "production" way.
  triggers = {
    redeployment = sha1(jsonencode([
      # healthcheck
      aws_api_gateway_resource.healthcheck_root.id,
      module.healthcheck_lambda_integration.method_id,
      module.healthcheck_lambda_integration.integration_id,
      # gigs
      aws_api_gateway_resource.gigs_root.id,
      module.get_gigs_lambda_integration.method_id,
      module.get_gigs_lambda_integration.integration_id,
      module.post_gig_lambda_integration.method_id,
      module.post_gig_lambda_integration.integration_id,
      # users
      aws_api_gateway_resource.users_root.id,
      module.get_users_lambda_integration.method_id,
      module.get_users_lambda_integration.integration_id,
      module.post_user_lambda_integration.method_id,
      module.post_user_lambda_integration.integration_id,
      # tickets
      aws_api_gateway_resource.tickets_root.id,
      module.get_tickets_lambda_integration.method_id,
      module.get_tickets_lambda_integration.integration_id,
      module.post_ticket_lambda_integration.method_id,
      module.post_ticket_lambda_integration.integration_id,
  ])) }
}


resource "aws_api_gateway_stage" "gigs_rest_api_stage" {
  description   = "${local.academy_sub_domain}-stage"
  deployment_id = aws_api_gateway_deployment.gigs_rest_api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.gigs_rest_api.id
  stage_name    = local.api_stage_name # to make a url like https://mydomain/api/
  tags          = local.tags

  depends_on = [
    aws_api_gateway_deployment.gigs_rest_api_deployment
  ]
}
