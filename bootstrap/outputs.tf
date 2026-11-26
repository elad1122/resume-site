output "state_bucket" {
  description = "S3 bucket that stores Terraform state."
  value       = aws_s3_bucket.state.id
}

output "backend_config_file" {
  description = "Backend settings file generated for the website stack."
  value       = abspath(local_file.backend_config.filename)
}
