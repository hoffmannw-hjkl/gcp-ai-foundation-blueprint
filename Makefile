.PHONY: help verify fmt validate test go-test diagrams-summary diagrams-sync diagrams-check install-hooks demo-light demo-enterprise sync-gtm

PROJECT_ID   ?= my-gcp-ai-project-id
REGION       ?= europe-west1
KMS_KEY_NAME ?=
TF_TOKEN_CMD = GOOGLE_OAUTH_ACCESS_TOKEN="$${GOOGLE_OAUTH_ACCESS_TOKEN:-$$(gcloud auth print-access-token 2>/dev/null || true)}"

help: ## Affiche l'aide interactive des commandes de démo et de vérification
	@echo "================================================================================"
	@echo " 🏗️  GCP AI Foundation Blueprint — Commandes de Démonstration & Gatekeeper"
	@echo "================================================================================"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

verify: ## Exécute le Gatekeeper M1L1 (terraform fmt, validate, audit sécurité & sync diagrammes)
	@./.agents/skills/terraform-blueprint-validation/scripts/verify.sh

fmt: ## Formate récursivement tous les modules Terraform (HCL canonique)
	@terraform fmt -recursive

validate: ## Initialise (sans backend) et valide la racine, les 12 modules et les exemples
	@SKIP_LIVE_PLAN=1 ./.agents/skills/terraform-blueprint-validation/scripts/verify.sh

test: ## Exécute les 14 tests unitaires Terraform mockés (100% hors-ligne)
	@terraform test -no-color

go-test: ## Exécute go vet et go test -race sur le démonstrateur RAG Go (04-rag-comparison-chatbot)
	@cd examples/04-rag-comparison-chatbot && go vet ./... && go test -race -v ./...

diagrams-summary: ## Affiche l'empreinte et la topologie extraites des fichiers Terraform live
	@python3 scripts/sync-diagrams.py --summary

diagrams-sync: ## Régénère le diagramme 2D Dendrite et le Flygram 3D JSON depuis l'IaC live
	@python3 scripts/sync-diagrams.py --write

diagrams-check: ## Vérifie zéro dérive entre Terraform, Dendrite 2D et Flygram 3D JSON
	@python3 scripts/sync-diagrams.py --check

install-hooks: ## Installe le hook Git pre-commit de synchronisation des diagrammes 2D/3D
	@./scripts/install-hooks.sh

demo-light: ## Simule un déploiement Profil Lightweight Serverless (Cloud Run + AR + GCS + BQ + Vertex AI)
	@$(TF_TOKEN_CMD) terraform plan -var="project_id=$(PROJECT_ID)" -var="region=$(REGION)" \
		-var="enable_gke=false" -var="enable_cloudrun=true" -var="enable_bastion=false" -var="enable_waf=false" -var="waf_enforce_sqli_xss=false" -var="enable_backup_dr=false" -var="enable_artifact_registry=true" -var="enable_kms=false" -var="enable_ai_governance=false" -var="enable_vpc_sc=false" -var="deletion_protection=false" -var="force_destroy=true"

demo-enterprise: ## Simule un déploiement Profil Full Enterprise Production (GKE + WAF + CMEK + Model Armor Floor + SWP + RLS + WORM)
	@$(TF_TOKEN_CMD) terraform plan -var="project_id=$(PROJECT_ID)" -var="region=$(REGION)" \
		-var="enable_gke=true" -var="enable_cloudrun=false" -var="enable_bastion=true" -var="enable_waf=true" -var="waf_enforce_sqli_xss=true" -var="nat_log_filter=ALL" -var="enable_backup_dr=true" -var="gke_backup_delete_lock_days=7" -var="gke_backup_retention_locked=true" -var="enable_artifact_registry=true" -var="enable_kms=true" -var="kms_protection_level=SOFTWARE" -var="enable_ai_governance=true" -var="enable_model_armor_floor_setting=true" -var="enable_secure_web_proxy=true" -var="enable_ingestion_sa=true" -var="enable_vector_rls=true" -var="rag_read_only_mode=true" -var="deletion_protection=true" -var="force_destroy=false" -var="kms_key_name=$(KMS_KEY_NAME)"

sync-gtm: ## Synchronise la branche courante vers cloud-gtm/gcp-ai-foundation-blueprint via Pull Request
	@./scripts/sync-gtm.sh --force
