module "argocd" {
  source = "../../modules/argocd-bootstrap"

  env             = "aws"
  repo_url        = var.repo_url
  repo_branch     = var.repo_branch
  github_username = var.github_username
  github_token    = var.github_token

  depends_on = [module.eks, kubernetes_storage_class_v1.gp3]
}

# --- Secrets consumed by LiteLLM and Open WebUI (kept out of Git) ---

resource "random_password" "webui_secret_key" {
  length  = 48
  special = false
}

resource "random_password" "litellm_master_key" {
  length  = 40
  special = false
}

resource "kubernetes_namespace_v1" "litellm" {
  metadata {
    name = "litellm"
  }
  depends_on = [module.eks]
}

resource "kubernetes_namespace_v1" "open_webui" {
  metadata {
    name = "open-webui"
  }
  depends_on = [module.eks]
}

resource "kubernetes_secret_v1" "litellm" {
  metadata {
    name      = "litellm-secrets"
    namespace = kubernetes_namespace_v1.litellm.metadata[0].name
  }
  data = {
    # LiteLLM requires master keys to start with "sk-".
    LITELLM_MASTER_KEY = "sk-${random_password.litellm_master_key.result}"
  }
}

resource "kubernetes_secret_v1" "open_webui" {
  metadata {
    name      = "open-webui-secrets"
    namespace = kubernetes_namespace_v1.open_webui.metadata[0].name
  }
  data = {
    WEBUI_SECRET_KEY = random_password.webui_secret_key.result
    OPENAI_API_KEY   = "sk-${random_password.litellm_master_key.result}"
  }
}
