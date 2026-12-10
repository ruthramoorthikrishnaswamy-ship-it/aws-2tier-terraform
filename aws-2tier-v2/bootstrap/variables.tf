variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "github_repo" {
  description = "owner/repo, e.g. yourname/aws-2tier-terraform"
  type        = string
}

variable "create_oidc_provider" {
  description = "set to false if your AWS account already has the GitHub OIDC provider"
  type        = bool
  default     = true
}
