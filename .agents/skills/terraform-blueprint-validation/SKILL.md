---
name: terraform-blueprint-validation
description: >-
  Validates, formats, and audits Terraform modules and live GCP infrastructure drift for gcp-ai-foundation-blueprint.
  Use when the user asks to "validate terraform", "check drift", "run terraform plan", "deploy blueprint",
  "audit WAF or IAM security", or "fix 403 ADC authentication errors".
---

# Terraform Blueprint Validation (`M1L1 Skills Framework` Compliant)

**Skill Patterns Combined**: *Tool Wrapper Skill* (Slide 13) • *Auth Recipe* (Slide 18) • *Generator / Experience Before Theory* (Slide 14) • *Reviewer Checklist* (Slide 15) • *Workflow Skill* (Slide 16).

---

## 1. Tool Wrapper & Auth Recipes (Slides 13 & 18)

Always use the pre-built Terraform binary and filter verbose output with `-no-color`:

```bash
TERRAFORM="${TERRAFORM:-$(command -v terraform || echo "$HOME/bin/terraform")}"
```

### Usage & Auth Recipe (Preventing 401/403 `USER_PROJECT_DENIED` Errors)
On Cloudtop environments, the default Application Default Credentials (ADC) belong to `insecure-cloudtop-shared-user`, which triggers `403 Caller does not have required permission to use project <YOUR_PROJECT_ID>`.
**Always inject the active `gcloud` OAuth access token** when running `plan` or `apply`:

```bash
GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token) $TERRAFORM plan -no-color | tail -n 25
```

---

## 2. Experience Before Theory — Known Gotchas (Slide 14)

The following production gotchas were discovered through real failures and must always be enforced:

1. **Cloud Billing Budget Perpetual Plan Diff (`modules/finops-budget`)**:
   - *Gotcha*: Passing `projects = ["projects/${var.project_id}"]` causes GCP Billing API to normalize the string to the numeric project number (`projects/123456789012`), creating a perpetual `1 to change` diff on every `terraform plan`.
   - *Rule*: Always reference `projects/${data.google_project.project.number}` in `google_billing_budget`.
2. **Cloud Armor WAF Blocking PDF Uploads (`modules/security-waf`)**:
   - *Gotcha*: Raw PDF binary streams trip OWASP CRS `xss-v33-stable` and `protocolattack-v33-stable` body inspection rules with HTTP `403 body_denied_by_security_policy`.
   - *Rule*: Always prepend the `excluded_upload_paths` exact POST CEL exclusion (`!(request.method == 'POST' && (request.path == '/api/documents/upload')) && ...`) strictly to body-sensitive OWASP rules (`xss-v33-stable` and `protocolattack-v33-stable`), never via `startsWith` or across all 8 OWASP rules.
3. **Backup & DR `google-beta` Provider (`versions.tf`)**:
   - *Gotcha*: `modules/backup-dr` uses `provider = google-beta` for both WORM vaults and Compute Engine VM backup plans (`vm_daily` + `bastion_daily`). Without an explicit `provider "google-beta"` block configured with `user_project_override = true` and `billing_project`, enabling `enable_backup_dr = true` fails on Argolis.
4. **Two Separate Workspaces (Never Hot-Toggle `enable_gke`)**:
   - *Gotcha*: Switching `enable_gke` / `enable_cloudrun` inside an existing live Terraform state destroys and recreates stateful clusters, PSA peering, and IAM policies.
   - *Rule*: Always isolate **Profile A (Dev/Demo Serverless)** and **Profile B (Sovereign Enterprise GKE)** into **two distinct Terraform workspaces or state files**.

---

## 3. Multi-Step Validation Workflow (Slide 16)

Run the bundled 4-stage verification script (plus `make go-test` when touching `examples/04-rag-comparison-chatbot/`):

```bash
# Offline 3-stage verification (fmt/validate + security/hygiene & diagram sync audit + 14 mocked tests)
SKIP_LIVE_PLAN=1 ./.agents/skills/terraform-blueprint-validation/scripts/verify.sh

# Full 4-stage verification (adds live GCP drift check when terraform.tfstate exists)
./.agents/skills/terraform-blueprint-validation/scripts/verify.sh

# Synchronize & verify 2D Dendrite + 3D Flygram JSON diagrams against live Terraform
make diagrams-sync
make diagrams-check

# Go RAG demonstrator static vet & race-detector unit tests (9 tests)
make go-test
```

### Step-by-Step Procedure
1. **Stage `[1/4]` Format & Static Validation**:
   ```bash
   $TERRAFORM fmt -recursive -check
   $TERRAFORM init -backend=false
   $TERRAFORM validate
   ```
   *(Automatically iterates across root, all 12 `modules/*`, and all `examples/*`).*
2. **Stage `[2/4]` Static Security, Hygiene & Diagram Sync Audit**:
   - Blocks unauthenticated public Cloud Run flags, singular BigQuery project-owner IAM typos (enforces `projectOwners`), missing WORM lock, missing GCS `public_access_prevention = "enforced"`, and internal Google URLs/workstation paths in GTM docs.
   - Runs `python3 scripts/sync-diagrams.py --check` to enforce zero drift and zero public-hygiene violations across `docs/diagrams/foundation_blueprint.flygram.json` (3D Flygram) and `docs/diagrams/foundation_blueprint_v3.dendrite` (2D Bento diagram).
3. **Stage `[3/4]` Offline Mocked Terraform Unit Tests (`14` tests)**:
   ```bash
   $TERRAFORM test -no-color
   ```
   *(Runs `tests/profiles.tftest.hcl`: Profile A FinOps defaults, Profile B CMEK/Governance/Bastion CMEK + VM Backup, Cloud Run WAF LB + scoped IAP, VPC-SC `restricted.googleapis.com` private DNS + KMS `HSM`, Lot 4 Model Armor Floor Settings + Cloud Secure Web Proxy + BigQuery RLS & Ingestion SA + Read-Only Inference SA, and negative variable validations).*
4. **Stage `[4/4]` Live Zero-Drift Check (if authenticated to GCP)**:
   ```bash
   GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token) $TERRAFORM plan -detailed-exitcode -no-color
   ```
   *(Exit code `0` confirms zero infrastructure drift).*

---

## 4. Reviewer Assessment Checklist (Slide 15)

Before approving any CL or PR on `gcp-ai-foundation-blueprint`, verify:
- [ ] Every variable in `variables.tf` has both `type` and `description` (Google Cloud Terraform style guide).
- [ ] Data-plane IAM bindings use resource-scoped resources (`google_storage_bucket_iam_member`, `google_bigquery_dataset_iam_member`, `google_iap_web_backend_service_iam_member` for Cloud Run LB / `google_iap_web_iam_member` for GKE Ingress) rather than `google_project_iam_member`.
- [ ] All `google_storage_bucket` resources (including Agent Engine staging and `scripts/bootstrap.sh` tfstate) enforce `public_access_prevention = "enforced"` and `uniform_bucket_level_access = true`.
- [ ] Cloud KMS CMEK (`SOFTWARE` or `HSM`) covers GCS, BigQuery (Lakehouse + `rag_embeddings` + Logs), Artifact Registry, Secret Manager, GKE, Cloud Run, Backup for GKE, and Bastion boot disk (`enable_bastion_cmek`).
- [ ] Lot 4 Agentic & RAG Zero-Trust controls are validated when enabled: Model Armor Floor Settings (`AI_PLATFORM` + `GOOGLE_MCP_SERVER`), Cloud Secure Web Proxy (`NEXT_HOP_ROUTING_MODE` + default `DENY` rule), BigQuery RLS (`allowed_principals`) + separated Ingestion SA (`ai-ingestion-sa`) vs Read-Only Inference SA (`rag_read_only_mode`), and gVisor MCP sandbox (`06-agent-mcp-sandbox-deployment.yaml`).
- [ ] `SKIP_LIVE_PLAN=1 ./.agents/skills/terraform-blueprint-validation/scripts/verify.sh` exits `0` (`14 passed, 0 failed`, including `scripts/sync-diagrams.py --check`), `make diagrams-check` and `make go-test` (**9 Go `-race` tests**) pass, and `README.md`, `README-EN.md`, `modules/*/README.md`, `docs/diagrams/*`, and `terraform.tfvars.example` match live code.
