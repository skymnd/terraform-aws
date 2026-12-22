# Shared settings for the units under deployment/personal/*.
# Units opt in with:
#   include "root" {
#     path = find_in_parent_folders("root.hcl")
#   }
#
# The existing terragrunt.hcl next to this file (which sources ../../main)
# is intentionally left alone.

locals {
  # Bucket name and region live in backend.hcl, which is git ignored.
  # Copy backend.hcl.example to create it.
  backend = read_terragrunt_config("${get_parent_terragrunt_dir()}/backend.hcl").locals

  # The unit (directory) name is also the Stack tag.
  stack = path_relative_to_include()

  # AWS region of each unit's provider. A new unit must be added here.
  regions = {
    ai     = "eu-west-1"
    org    = "eu-west-2"
    backup = "eu-west-2"
  }
}

# The provider and terraform settings are the same for every unit, so they are
# generated into each unit's working copy instead of being kept in each stack.
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region  = "${local.regions[local.stack]}"
      profile = "admin"

      default_tags {
        tags = {
          ManagedBy = "terraform"
          Stack     = "${local.stack}"
        }
      }
    }
  EOF
}

generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    terraform {
      required_version = ">= 1.5.0"

      required_providers {
        aws = {
          source  = "hashicorp/aws"
          version = "~> 6.0"
        }
      }

      # Configured by remote_state below.
      backend "s3" {}
    }
  EOF
}

remote_state {
  backend = "s3"

  config = {
    bucket = local.backend.bucket
    # Everything under aws/ so the TerraformState permission set needs a
    # single aws/* rule instead of one entry per unit.
    key     = "aws/${path_relative_to_include()}/terraform.tfstate"
    region  = local.backend.region
    profile = "terraform-state"
    encrypt = true

    # The bucket already exists and is managed elsewhere. Do not let
    # Terragrunt try to reconfigure it.
    disable_bucket_update = true
  }
}
