output "kubeconfig_path" {
  description = "Kubeconfig for the kind cluster."
  value       = kind_cluster.this.kubeconfig_path
}

output "argocd_admin_password_command" {
  description = "Prints the initial Argo CD admin password."
  value       = module.argocd.admin_password_command
}
