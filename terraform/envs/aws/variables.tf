variable "name" {
  description = "Name prefix for the VPC, EKS cluster and IAM roles."
  type        = string
  default     = "openwebui"
}

variable "aws_region" {
  description = "AWS region for EKS and Bedrock. Keep in sync with aws_region_name in gitops/workloads/litellm/config.yaml."
  type        = string
  default     = "us-east-1"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version."
  type        = string
  default     = "1.34"
}

variable "vpc_cidr" {
  description = "CIDR for the VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "node_instance_types" {
  description = "Instance types for the managed node group."
  type        = list(string)
  default     = ["m6i.large"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "repo_url" {
  description = "HTTPS URL of your GitHub repo, e.g. https://github.com/<you>/openwebui.git"
  type        = string
}

variable "repo_branch" {
  type    = string
  default = "main"
}

variable "github_username" {
  type    = string
  default = ""
}

variable "github_token" {
  type      = string
  default   = ""
  sensitive = true
}
