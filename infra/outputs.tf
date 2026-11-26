output "website_url" {
  description = "Public URL of the website."
  value       = "https://${aws_cloudfront_distribution.site.domain_name}"
}

output "bucket_name" {
  description = "Private S3 bucket that holds the website files."
  value       = aws_s3_bucket.site.id
}

output "budget_name" {
  description = "Monthly cost budget for this site, if budget_alert_email is set."
  value       = one(aws_budgets_budget.site[*].name)
}

output "cloudfront_distribution_id" {
  description = "Use it to invalidate the cache manually: aws cloudfront create-invalidation --distribution-id <id> --paths '/*'"
  value       = aws_cloudfront_distribution.site.id
}
