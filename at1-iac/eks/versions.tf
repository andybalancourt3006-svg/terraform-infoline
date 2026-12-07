terraform {
  # 1.10 minimum : verrouillage de l'état directement dans S3 (use_lockfile), sans table DynamoDB
  required_version = ">= 1.10.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}
