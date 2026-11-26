variable "aws_region" {
  description = "Region for the S3 bucket. CloudFront itself is global."
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Used to name and tag resources."
  type        = string
  default     = "resume-site"
}

variable "owner" {
  description = "Value of the owner tag on every resource."
  type        = string
  default     = "elad-alayoff"
}

variable "site_dir" {
  description = "Folder with the static website files, relative to this module."
  type        = string
  default     = "../site"
}

variable "budget_alert_email" {
  description = "Email for budget alerts. Leave empty to skip creating the budget. Set it in terraform.tfvars (gitignored) to keep it out of the repo."
  type        = string
  default     = ""
}

variable "monthly_budget_usd" {
  description = "Monthly budget for CloudFront + S3, in USD."
  type        = number
  default     = 2

  validation {
    condition     = var.monthly_budget_usd > 0
    error_message = "monthly_budget_usd must be greater than 0."
  }
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 = North America + Europe edge locations (cheapest)."
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "price_class must be PriceClass_100, PriceClass_200 or PriceClass_All."
  }
}
