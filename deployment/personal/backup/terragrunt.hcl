include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # The double slash makes Terragrunt copy the whole repository so that the
  # relative ../../modules references inside infrastructure/backup keep working.
  source = "../../..//infrastructure/backup"
}
