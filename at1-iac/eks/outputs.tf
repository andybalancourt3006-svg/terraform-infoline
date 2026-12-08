output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "configure_kubectl" {
  description = "Commande pour connecter kubectl au cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "github_actions_role_arn" {
  description = "À copier dans GitHub : Settings > Secrets and variables > Actions > Variables > AWS_ROLE_ARN"
  value       = aws_iam_role.github_deployer.arn
}
