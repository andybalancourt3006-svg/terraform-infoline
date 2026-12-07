# Bucket qui conserve l'état (tfstate) des autres projets Terraform (eks/, lambda/).
# Créé une seule fois, avec un état local, avant tout le reste.
resource "aws_s3_bucket" "tfstate" {
  bucket = var.bucket_name
}

# Historique des versions : on peut revenir à un état précédent en cas d'erreur.
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration { status = "Enabled" }
}

# Chiffrement au repos : le tfstate peut contenir des informations sensibles.
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

# Aucun accès public possible.
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
