variable "cluster_name" {
  description = "Name of the kind cluster."
  type        = string
  default     = "openwebui"
}

variable "node_image" {
  description = "kindest/node image. Empty = the provider's default for this kind version."
  type        = string
  default     = ""
}

variable "repo_url" {
  description = "HTTPS URL of your GitHub repo, e.g. https://github.com/<you>/openwebui.git"
  type        = string
}

variable "repo_branch" {
  description = "Branch Argo CD tracks."
  type        = string
  default     = "main"
}

variable "github_username" {
  description = "GitHub username (private repo only)."
  type        = string
  default     = ""
}

variable "github_token" {
  description = "GitHub token with read access (private repo only)."
  type        = string
  default     = ""
  sensitive   = true
}
