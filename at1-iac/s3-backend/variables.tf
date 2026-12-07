variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

# Le nom d'un bucket S3 est unique au monde : il est fourni dans terraform.tfvars (non versionné).
variable "bucket_name" {
  type        = string
  description = "Nom du bucket qui stocke l'état Terraform (ex. infoline-tfstate-<identifiant>)"
}
