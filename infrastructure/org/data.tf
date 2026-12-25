data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_organizations_organization" "this" {}
data "aws_ssoadmin_instances" "this" {}

# This group only exists after Authentik has provisioned it over SCIM.
data "aws_identitystore_group" "admins" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = var.admin_group_name
    }
  }
}
