include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # The double slash makes Terragrunt copy the whole repository so that the
  # relative ../../modules references inside infrastructure/ai keep working.
  source = "../../..//infrastructure/ai"

}
