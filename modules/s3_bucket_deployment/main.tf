resource "null_resource" "bucket_deployment" {
  # Make a map of sha256 hashes of all file contents
  # Trigger if any hash changes (so, any file names or contents)
  triggers = {
    file_hashes = jsonencode({
      for fn in fileset("${var.source_directory}", "**") :
      fn => filesha256("${var.source_directory}/${fn}")
    })
  }

  # Uses aws s3 sync --delete to achieve prune behavior
  provisioner "local-exec" {
      command = <<-EOT
        aws s3 sync ${var.source_directory} \
          s3://${var.destination_bucket} \
          --delete
      EOT
  }
  provisioner "local-exec" {
    command = <<-EOT
        echo "Running sync from ${var.source_directory} \
          to ${var.destination_bucket}"
      EOT
  }
}
