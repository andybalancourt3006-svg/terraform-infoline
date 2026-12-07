variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = { Project = "InfoLine", ManagedBy = "Terraform" }
  }
}
