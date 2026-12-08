variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

variable "cluster_name" {
  type    = string
  default = "infoline-eks"
}

# Même version que le cluster K3s local (v1.37) : ce qui est testé en local est valable dans le cloud.
# EKS 1.37 : support standard jusqu'au 01/12/2027 (documentation AWS consultée le 07/12/2026).
variable "kubernetes_version" {
  type    = string
  default = "1.37"
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium" # 2 vCPU / 4 Go : l'application + PostgreSQL tiennent sur 2 nœuds
}

variable "node_count" {
  type    = number
  default = 2
}

variable "github_repository" {
  type    = string
  default = "andybalancourt3006-svg/terraform-infoline"
}

variable "create_github_oidc_provider" {
  description = "false si le fournisseur OIDC GitHub existe déjà dans le compte AWS"
  type        = bool
  default     = true
}
