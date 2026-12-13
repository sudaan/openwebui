output "namespace" {
  description = "Namespace Argo CD is installed in."
  value       = local.namespace
}

output "admin_password_command" {
  description = "Command that prints the initial Argo CD admin password."
  value       = "kubectl -n ${local.namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
}
