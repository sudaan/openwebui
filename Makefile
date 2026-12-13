SHELL := /bin/bash

LOCAL_DIR  := terraform/envs/local
AWS_DIR    := terraform/envs/aws
LOCAL_KUBE := $(abspath $(LOCAL_DIR))/kubeconfig

# kind (via the Terraform kind provider) needs the Colima Docker socket.
COLIMA_PROFILE ?= default
export DOCKER_HOST ?= unix://$(HOME)/.colima/$(COLIMA_PROFILE)/docker.sock

# Which cluster `make ui` / `make argocd-ui` talk to: local (default) or aws.
ENV ?= local
ifeq ($(ENV),local)
  KUBECTL := kubectl --kubeconfig $(LOCAL_KUBE)
else
  KUBECTL := kubectl
endif

.PHONY: help colima-check set-repo fmt validate local-up local-down aws-init aws-up aws-down status ui argocd-ui argocd-password

help:
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk -F':.*?## ' '{printf "  %-16s %s\n", $$1, $$2}'

colima-check: ## Fail fast if Colima isn't running
	@colima status -p $(COLIMA_PROFILE) >/dev/null 2>&1 || { \
	  echo "Colima is not running. Start it with:"; \
	  echo "  colima start --cpu 4 --memory 8 --disk 60"; exit 1; }

set-repo: ## Point gitops Applications at your repo: make set-repo REPO=https://github.com/<you>/openwebui.git
	@test -n "$(REPO)" || { echo "usage: make set-repo REPO=https://github.com/<you>/<repo>.git"; exit 1; }
	@grep -rl 'https://github.com/CHANGE-ME/openwebui.git' gitops | xargs sed -i '' 's#https://github.com/CHANGE-ME/openwebui.git#$(REPO)#g'
	@echo "Updated gitops/apps/* to $(REPO). Commit and push before running local-up/aws-up."

fmt: ## terraform fmt everything
	terraform fmt -recursive terraform

validate: ## terraform validate both envs (no backend, no cloud calls)
	cd $(LOCAL_DIR) && terraform init -backend=false -input=false >/dev/null && terraform validate
	cd $(AWS_DIR) && terraform init -backend=false -input=false >/dev/null && terraform validate

# ---------- local (kind on Colima) ----------

local-up: colima-check ## Create kind cluster + Argo CD; Argo CD deploys Open WebUI + Ollama
	cd $(LOCAL_DIR) && terraform init -input=false && terraform apply
	@echo; echo "Watch sync:  make status"; echo "Open UI:     make ui   (http://localhost:8080)"

local-down: colima-check ## Destroy the kind cluster (kind delete removes everything inside it)
	cd $(LOCAL_DIR) && terraform destroy

# ---------- aws (EKS + Bedrock) ----------

aws-init: ## terraform init with the S3 backend (needs terraform/envs/aws/backend.hcl)
	cd $(AWS_DIR) && terraform init -backend-config=backend.hcl

aws-up: ## Create VPC + EKS + Argo CD; Argo CD deploys LiteLLM + Open WebUI
	cd $(AWS_DIR) && terraform apply
	cd $(AWS_DIR) && eval "$$(terraform output -raw update_kubeconfig_command)"

aws-down: ## Remove Argo CD apps (so PVCs/EBS volumes are cleaned up), then destroy
	-kubectl -n argocd patch application root-aws --type merge -p '{"spec":{"syncPolicy":null}}'
	-kubectl -n argocd delete applications --all --wait=true --timeout=5m
	cd $(AWS_DIR) && terraform destroy

# ---------- day-to-day (ENV=local|aws) ----------

status: ## Argo CD application sync/health
	$(KUBECTL) -n argocd get applications

ui: ## Port-forward Open WebUI to http://localhost:8080
	$(KUBECTL) -n open-webui port-forward svc/open-webui 8080:80

argocd-password: ## Print the initial Argo CD admin password
	@$(KUBECTL) -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo

argocd-ui: argocd-password ## Port-forward Argo CD to http://localhost:8081 (user: admin)
	$(KUBECTL) -n argocd port-forward svc/argocd-server 8081:80
