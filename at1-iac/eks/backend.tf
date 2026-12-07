# État Terraform stocké dans le bucket créé par ../s3-backend.
# Les valeurs (bucket, clé, région) sont données à l'initialisation :
#   terraform init -backend-config=backend.hcl
terraform {
  backend "s3" {}
}
