locals {
  namespace = "argocd"
}

resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = local.namespace
  create_namespace = true
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  wait             = true
  timeout          = 900

  values = concat([
    yamlencode({
      dex           = { enabled = false }
      notifications = { enabled = false }
      configs = {
        params = {
          # TLS is terminated by kubectl port-forward / the ingress in front of it.
          "server.insecure" = true
        }
      }
    })
  ], var.argocd_values)
}

# Credentials for a private GitHub repo. Argo CD picks this up via the label.
resource "kubernetes_secret_v1" "repo" {
  count = var.github_token == "" ? 0 : 1

  metadata {
    name      = "gitops-repo"
    namespace = local.namespace
    labels = {
      "argocd.argoproj.io/secret-type" = "repository"
    }
  }

  data = {
    type     = "git"
    url      = var.repo_url
    username = var.github_username
    password = var.github_token
  }

  depends_on = [helm_release.argocd]
}

# Root "app of apps": everything under gitops/apps/<env> is managed by Argo CD from here on.
resource "helm_release" "root_app" {
  name       = "argocd-root"
  namespace  = local.namespace
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = var.argocd_apps_chart_version

  values = [
    yamlencode({
      applications = {
        "root-${var.env}" = {
          namespace  = local.namespace
          project    = "default"
          finalizers = ["resources-finalizer.argocd.argoproj.io"]
          source = {
            repoURL        = var.repo_url
            targetRevision = var.repo_branch
            path           = "gitops/apps/${var.env}"
          }
          destination = {
            server    = "https://kubernetes.default.svc"
            namespace = local.namespace
          }
          syncPolicy = {
            automated = { prune = true, selfHeal = true }
          }
        }
      }
    })
  ]

  depends_on = [helm_release.argocd, kubernetes_secret_v1.repo]
}
