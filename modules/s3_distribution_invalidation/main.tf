resource "null_resource" "invalidate_cache" {

  triggers = {
    # always make a new invalidation
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = "aws cloudfront create-invalidation --distribution-id ${var.cloudfront_distribution_id} --paths '/*'"
  }
  provisioner "local-exec" {
    command = "echo 'Running create-invalidation on distribution-id ${var.cloudfront_distribution_id}'"
  }
}
