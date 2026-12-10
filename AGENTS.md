# Specialized AI Agents & Skills — `gcp-ai-foundation-blueprint`

This repository implements the **Google Cloud Elevate 2026 & EMEA SPARK** AI-Native Software Engineering architecture. It includes specialized subagents (`.agents/agents/`) and on-demand procedural skills (`.agents/skills/`) discovered automatically by **Jetski**, **Antigravity**, and **Gemini CLI**.

---

## 🤖 Specialized Repository Subagents (`.agents/agents/`)

| Subagent Name | Role & Specialization | When to Invoke (`invoke_subagent`) |
| :--- | :--- | :--- |
| **[`secops-auditor`](.agents/agents/secops-auditor.md)** | **Senior Cloud Security & SaferGCP Auditor** | Before committing `.tf` changes: audits resource-scoped IAM bindings, Argolis zero-public-IP rules, Cloud Armor OWASP WAF + Cloud Run External HTTPS LB (Serverless NEG + backend-scoped IAP), Bastion CMEK & SA-scoped IAP firewall, Cloud KMS CMEK (`SOFTWARE`/`HSM`), VPC-SC private DNS (`restricted.googleapis.com`), and AI Governance (`modules/ai-governance` Model Armor / Secret Manager / Agent Engine staging / PT queue / VPC-SC). |
| **[`finops-advisor`](.agents/agents/finops-advisor.md)** | **Cloud FinOps & Architecture Profile Advisor** | When sizing deployments across **2 separate Terraform workspaces** (`Profile A Serverless Demo` vs `Profile B Sovereign Enterprise`), verifying Lots 1–3 FinOps defaults (`cpu_idle = true`, `nat_log_filter = "ERRORS_ONLY"`, auto-disabled PSA & auto VPC Flow Logs exclusion without GKE), tuning GCS lifecycle / Artifact Registry cleanup policies, or configuring Cloud Billing budget alerts. |
| **[`dr-chaos-architect`](.agents/agents/dr-chaos-architect.md)** | **Resilience, Backup-DR & Multi-Region Architect** | When modifying `modules/backup-dr`, `modules/bastion`, or `modules/compute-gke`: verifies WORM Backup Vaults (`google-beta`), `gke_backup_delete_lock_days` & `gke_backup_retention_locked`, GKE Backup addon sync, Compute Engine VM daily backup plan (`vm_daily`) + Bastion association (`bastion_daily`), and stateful deletion protection. |

---

## 🛠️ Repository Skills (`.agents/skills/`)

| Skill Name | Path | Description |
| :--- | :--- | :--- |
| **`terraform-blueprint-validation`** | [`.agents/skills/terraform-blueprint-validation/SKILL.md`](.agents/skills/terraform-blueprint-validation/SKILL.md) | Automated 4-stage gatekeeper (`verify.sh`): `terraform fmt`/`validate` (root + 12 modules + examples), static security/hygiene audit, **12 offline mocked Terraform unit tests** (`tests/profiles.tftest.hcl`), optional zero-drift live `terraform plan`, plus `make go-test` for the Go RAG demo and bilingual README sync. |

---

## 🎬 Quick Demo Prompts (How to Trigger Each Agent Live)

- **Trigger `secops-auditor`**:
  > `"Invoke secops-auditor to audit modules/security-waf/main.tf and modules/networking/main.tf for Cloud Run External HTTPS LB scoped IAP, PDF upload path exclusions, and VPC-SC restricted.googleapis.com private DNS."`
- **Trigger `finops-advisor`**:
  > `"Invoke finops-advisor to compare Profile A (Cloud Run Direct VPC Egress, cpu_idle=true, ERRORS_ONLY NAT, auto-disabled PSA) vs Profile B (GKE Autopilot + HSM/SOFTWARE CMEK + WORM) across separate Terraform workspaces in terraform.tfvars.example."`
- **Trigger `dr-chaos-architect`**:
  > `"Invoke dr-chaos-architect to verify that modules/backup-dr, modules/bastion, and modules/compute-gke synchronize WORM Backup Vaults, the GKE Backup agent, and the daily Bastion VM backup plan association."`
- **Run the M1L1 Gatekeeper & Go Tests**:
  ```bash
  # Full 4-stage Terraform gatekeeper (or SKIP_LIVE_PLAN=1 for offline runs; 12 mocked tests)
  ./.agents/skills/terraform-blueprint-validation/scripts/verify.sh

  # Go RAG demo static vet & race-detector unit tests
  make go-test
  ```

