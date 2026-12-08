# ============================================================
# Connexion du pipeline GitHub Actions au cluster EKS, SANS clé AWS stockée dans GitHub (OIDC).
#
#  1. GitHub signe un jeton d'identité (OIDC) pour le job "Déploiement CLOUD".
#  2. AWS vérifie ce jeton : seul ce dépôt, et seulement l'environnement GitHub "cloud", peut prendre le rôle.
#  3. Le rôle reçoit des identifiants temporaires (1 h) : rien à faire tourner, rien qui puisse fuiter.
#  4. Dans le cluster, ce rôle n'est administrateur QUE du namespace infoline-cloud.
# ============================================================

# Fournisseur d'identité GitHub : un seul par compte AWS.
# S'il existe déjà dans le compte : terraform apply -var create_github_oidc_provider=false
resource "aws_iam_openid_connect_provider" "github" {
  count          = var.create_github_oidc_provider ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_caller_identity" "current" {}

locals {
  github_oidc_arn = var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
}

resource "aws_iam_role" "github_deployer" {
  name = "${var.cluster_name}-github-deployer"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = local.github_oidc_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          # Uniquement ce dépôt ET l'environnement GitHub "cloud" (protégé par une approbation manuelle)
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_repository}:environment:cloud"
        }
      }
    }]
  })
}

# Côté AWS : le seul droit est de lire la description du cluster (pour "aws eks update-kubeconfig")
resource "aws_iam_role_policy" "github_deployer" {
  name = "describe-cluster"
  role = aws_iam_role.github_deployer.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["eks:DescribeCluster"]
      Resource = "arn:aws:eks:${var.aws_region}:${data.aws_caller_identity.current.account_id}:cluster/${var.cluster_name}"
    }]
  })
}

# Côté Kubernetes : le rôle n'est administrateur que du namespace infoline-cloud
# (même principe que le compte github-deployer sur K3s : il ne voit pas le reste du cluster).
resource "aws_eks_access_entry" "github_deployer" {
  cluster_name  = module.eks.cluster_name
  principal_arn = aws_iam_role.github_deployer.arn
}

resource "aws_eks_access_policy_association" "github_deployer" {
  cluster_name  = module.eks.cluster_name
  principal_arn = aws_iam_role.github_deployer.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"
  access_scope {
    type       = "namespace"
    namespaces = ["infoline-cloud"]
  }
  depends_on = [aws_eks_access_entry.github_deployer]
}
