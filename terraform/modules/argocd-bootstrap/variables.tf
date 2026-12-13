variable "env" {
  description = "Environment name; selects gitops/apps/<env> as the root app-of-apps path."
  type        = string

  validation {
    condition     = contains(["local", "aws"], var.env)
    error_message = "env must be \"local\" or \"aws\"."
  }
}

variable "repo_url" {
  description = "HTTPS URL of the GitHub repo Argo CD syncs from, e.g. https://github.com/<you>/openwebui-platform.git"
  type        = string
}

variable "repo_branch" {
  description = "Git branch/revision Argo CD tracks."
  type        = string
  default     = "main"
}

variable "github_username" {
  description = "GitHub username (only needed for a private repo)."
  type        = string
  default     = ""
}

variable "github_token" {
  description = "GitHub fine-grained token with read access to the repo. Leave empty for a public repo."
  type        = string
  default     = ""
  sensitive   = true
}

variable "argocd_chart_version" {
  description = "Version of the argo/argo-cd Helm chart."
  type        = string
  default     = "7.8.2"
}

variable "argocd_apps_chart_version" {
  description = "Version of the argo/argocd-apps Helm chart (used to create the root Application)."
  type        = string
  default     = "2.0.2"
}

variable "argocd_values" {
  description = "Extra Helm values (YAML strings) merged into the Argo CD release."
  type        = list(string)
  default     = []
}
