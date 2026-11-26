variable "aws_region" {
  description = "Region for the state bucket."
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name, used in the bucket name and tags."
  type        = string
  default     = "resume-site"
}

variable "owner" {
  description = "Value of the owner tag."
  type        = string
  default     = "elad-alayoff"
}
