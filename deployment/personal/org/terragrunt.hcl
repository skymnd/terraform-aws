include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  # The double slash makes Terragrunt copy the whole repository so that the
  # relative ../../modules references inside infrastructure/org keep working.
  source = "../../..//infrastructure/org"
}

inputs = {
  # Scopes the TerraformState permission set to the state bucket (from backend.hcl).
  state_bucket_name = include.root.locals.backend.bucket
}
