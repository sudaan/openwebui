# Remote state in S3 with native lockfile (Terraform >= 1.10).
# Partial config: supply bucket/key/region with `terraform init -backend-config=backend.hcl`
# (see backend.hcl.example). The bucket must already exist.
terraform {
  backend "s3" {}
}
