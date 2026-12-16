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
