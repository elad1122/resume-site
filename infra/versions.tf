terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Local state by default, so `terraform apply` works on a fresh clone.
  # To use remote state with native S3 locking, create a state bucket and uncomment:
  #
  # backend "s3" {
  #   bucket       = "<your-state-bucket>"
  #   key          = "resume-site/terraform.tfstate"
  #   region       = "eu-north-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      project    = var.project_name
      managed-by = "terraform"
      owner      = var.owner
    }
  }
}
