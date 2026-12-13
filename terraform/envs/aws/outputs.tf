output "cluster_name" {
  value = module.eks.cluster_name
}

output "update_kubeconfig_command" {
  description = "Adds the EKS cluster to your kubeconfig."
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.aws_region}"
}

output "litellm_role_arn" {
  value = aws_iam_role.litellm.arn
}

output "argocd_admin_password_command" {
  value = module.argocd.admin_password_command
}
