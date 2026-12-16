# IAM Identity Center is a regional service. This instance lives in eu-west-2.
provider "aws" {
  region  = var.region
  profile = "admin"

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Stack     = "org"
    }
  }
}
