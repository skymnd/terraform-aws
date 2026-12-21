data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_organizations_organization" "this" {
  return_organization_only = true
}
data "aws_ssoadmin_instances" "this" {}

# These groups only exist after Authentik has provisioned them over SCIM.
data "aws_identitystore_group" "ergo_users" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = var.ergo_users_group_name
    }
  }
}

data "aws_identitystore_group" "admins" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = var.admin_group_name
    }
  }
}
