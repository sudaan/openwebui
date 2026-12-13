resource "kind_cluster" "this" {
  name            = var.cluster_name
  node_image      = var.node_image == "" ? null : var.node_image
  kubeconfig_path = abspath("${path.module}/kubeconfig")
  wait_for_ready  = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"
    }
  }
}

module "argocd" {
  source = "../../modules/argocd-bootstrap"

  env             = "local"
  repo_url        = var.repo_url
  repo_branch     = var.repo_branch
  github_username = var.github_username
  github_token    = var.github_token

  depends_on = [kind_cluster.this]
}

# --- Secrets consumed by the Open WebUI chart (kept out of Git) ---

resource "kubernetes_namespace_v1" "open_webui" {
  metadata {
    name = "open-webui"
  }

  depends_on = [kind_cluster.this]
}

resource "random_password" "webui_secret_key" {
  length  = 48
  special = false
}

resource "kubernetes_secret_v1" "open_webui" {
  metadata {
    name      = "open-webui-secrets"
    namespace = kubernetes_namespace_v1.open_webui.metadata[0].name
  }

  data = {
    WEBUI_SECRET_KEY = random_password.webui_secret_key.result
  }
}
