terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Configured by Terragrunt (see deployment/personal/root.hcl).
  backend "s3" {}
}
