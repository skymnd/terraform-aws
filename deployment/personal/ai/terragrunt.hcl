include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # The double slash makes Terragrunt copy the whole repository so that the
  # relative ../../modules references inside infrastructure/ai keep working.
  source = "../../..//infrastructure/ai"

  # Personal values (such as the budget email) live in local.tfvars, which is
  # git ignored. Copy local.tfvars.example to create it.
  extra_arguments "local_vars" {
    commands           = get_terraform_commands_that_need_vars()
    required_var_files = ["${get_terragrunt_dir()}/local.tfvars"]
  }
}
