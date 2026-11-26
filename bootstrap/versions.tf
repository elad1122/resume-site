terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  # Step 1: leave this commented out and run `terraform apply` with local state.
  # Step 2 (optional): uncomment, then run `terraform init "-backend-config=../infra/backend.hcl" -migrate-state`
  #                    to move this bootstrap's own state into the bucket it created.
  #
  # backend "s3" {
  #   key = "bootstrap/terraform.tfstate"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      project    = var.project_name
      managed-by = "terraform"
      owner      = var.owner
      component  = "tfstate"
    }
  }
}
