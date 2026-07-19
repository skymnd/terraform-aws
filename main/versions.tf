terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    key     = "authentik/terraform.tfstate"
    profile = "terraform-state"
  }
}

provider "aws" {
  region  = "eu-west-1"
  profile = "admin"
}