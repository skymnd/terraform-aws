provider "aws" {
  region  = var.region
  profile = "admin"

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Stack     = "ai"
    }
  }
}
