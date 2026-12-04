# Specialized AI Agents & Skills — `gcp-ai-foundation-blueprint`

This repository implements the **Google Cloud Elevate 2026 & EMEA SPARK** AI-Native Software Engineering architecture. It includes specialized subagents (`.agents/agents/`) and on-demand procedural skills (`.agents/skills/`) discovered automatically by **Jetski**, **Antigravity**, and **Gemini CLI**.

---

## 🤖 Specialized Repository Subagents (`.agents/agents/`)

| Subagent Name | Role & Specialization | When to Invoke (`invoke_subagent`) |
| :--- | :--- | :--- |
| **[`secops-auditor`](.agents/agents/secops-auditor.md)** | **Senior Cloud Security & SaferGCP Auditor** | Before committing `.tf` changes: audits resource-scoped IAM bindings, Argolis zero-public-IP rules, Cloud Armor OWASP WAF rules (`waf_enforce_sqli_xss`), Cloud KMS CMEK (`modules/security-kms`), and AI Governance (`modules/ai-governance` Model Armor / Secret Manager / VPC-SC). |
| **[`finops-advisor`](.agents/agents/finops-advisor.md)** | **Cloud FinOps & Architecture Profile Advisor** | When sizing deployments (`Profile A Serverless Demo` vs `Profile B Sovereign Enterprise`), tuning GCS storage classes, Artifact Registry cleanup policies (`modules/artifact-registry`), or configuring Cloud Billing budget alerts. |
| **[`dr-chaos-architect`](.agents/agents/dr-chaos-architect.md)** | **Resilience, Backup-DR & Multi-Region Architect** | When modifying `modules/backup-dr` or `modules/compute-gke`: verifies WORM Backup Vaults (`google-beta`), `gke_backup_delete_lock_days`, GKE Backup addon sync, and deletion protection. |

---

## 🛠️ Repository Skills (`.agents/skills/`)

| Skill Name | Path | Description |
| :--- | :--- | :--- |
| **`terraform-blueprint-validation`** | [`.agents/skills/terraform-blueprint-validation/SKILL.md`](.agents/skills/terraform-blueprint-validation/SKILL.md) | Automated workflow for `terraform fmt`, `terraform validate`, `GOOGLE_OAUTH_ACCESS_TOKEN` zero-drift `terraform plan`, and bilingual README sync. |

---

## 🎬 Quick Demo Prompts (How to Trigger Each Agent Live)

- **Trigger `secops-auditor`**:
  > `"Invoke secops-auditor to audit modules/security-waf/main.tf and verify SaferGCP compliance and PDF upload path exclusions."`
- **Trigger `finops-advisor`**:
  > `"Invoke finops-advisor to compare Profile A (Cloud Run Direct VPC Egress) vs Profile B (GKE Autopilot + WORM) in terraform.tfvars.example."`
- **Trigger `dr-chaos-architect`**:
  > `"Invoke dr-chaos-architect to verify that modules/backup-dr and modules/compute-gke properly synchronize WORM Backup Vaults and the GKE Backup agent."`
- **Run the M1L1 Gatekeeper Script**:
  ```bash
  ./.agents/skills/terraform-blueprint-validation/scripts/verify.sh
  ```

