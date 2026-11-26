terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Remote state in S3 with native locking (no DynamoDB).
  # The bucket comes from ../bootstrap, which also writes backend.hcl:
  #   terraform init "-backend-config=backend.hcl"
  backend "s3" {
    key = "resume-site/terraform.tfstate"
  }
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
