# 🎬 Step-by-Step Demo Playbook — `gcp-ai-foundation-blueprint`

> 🌐 **[Lire ce Guide de Démo en Français 🇫🇷](DEMO_PLAYBOOK.md)** | 🏠 **[Back to Main README](../README-EN.md)** | 🗺️ **[Dendrite v3.3 & Draw.io Diagrams](architecture-gcpdraw.md)**


> 🎨 **Interactive Dendrite v3.3 Architecture (Bento Matrix 16:9) & 3D Flygram**: You can switch to the **`🗺️ Interactive Dendrite v3.3 Diagram`** tab directly inside the app's **`🏗️ Architecture GCP (X-Ray)`** modal, open it full-screen in [**Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVrrctpIFv7PU3Qx2ZRdA1gIsMFVuzUyxsRlMAQRe3ayKVUjtUBroWZbki-ZTdU-xL7L_t9H2SfZc7p14-LYTjKZSVEBult9vnO_YMECh4mRgP-OScAdFlZdT4RRyfEEsyOPB8fE4XdByeZBGJG-vTrxY0b-TMo_1OlRg7XL-U5fMBaoLdZmDZZu9ZZMUN-ZMurLXc3pNNvZg6dU3Jg-jdSluqbX9Wa6Z8azKbuP5E7LPWwcZk91qXBOOMKWmw51bKalmydxaEaC36grG41mvdXKrxQutdn1wksouvJfuWRGDz4jP_UXHE79WnI93z8mkaBBuKKCBVGFhPLOa8-JFsdEqxCXB1GX-1xsnFtRx_GCOZwpfUqvNYSNFO0oFmzCeU4BALRd6jrl9P7kxvIPtu4cua3yBt16rVUhM8n5hDpeHMLSYaWU0dT1CpnTFay21xCCHOym1myU1arpfWTqsE9nzL9m3nwRHcPFvlMpeTaqvdznfO6zrs9jRIeLyVPtnK8xE96SRUz8wgNWYIq1Xc1l20y16azptp_DlF5gCnlRTB2uMfUqM54iV_XWDq5yyL17Zsdo2RuQXRus9nAbsntIGe38rpD7_JaJgAY22xTzodtkdIeY63an8yzb2Y25-fWYJyzksdhC7DL3CDx1W8oO0zuN31XKY0btBYScvuDxas1BnYbd3oTsAAUW7BW26_r-Jvwt8FoRfDMFrz0HfOPzJoLBdwd4mzHqbFl1Bj7brjdfCF7_huCN5YyJXZLvsCY9elzy6faLwWeS178BeDviAvMRAL9LqLeBwCI5fQgGqxh6VUw-G0y9yjPaU6y04b7dmMN4dlbYSdKnOp7zkpxKFrTaLq-olCJ40vC9OWYCn7kRiBmXrtK1pec4PkR4mS3GPPRUsZCeLaaLQkpEawkXFEoKTJoxK3if4E5sR5uCbP9hBYly-2OKsg883NGHN_EskeaMhvB0UcSVVMI6ukAq4SNtU5hJwbchSX1NEs2dcshRN7Qiah1wypzwk6ovLFlgWMa5dcbjwKHIu4U0V8ILsE6KvMhnWTlC5HFinJP8OMmP_-9f_wYS1SEwCmcHNECqRNLbY7HgK1a9Y2FU3y-XQhTW8XZpVvLpA49BGksaCe--BFUdBWN5Xyp_rJPCC_RV_tgg-NLVS640SeFVLn0ohSAEfL5cr2ltV4BCC5-0Wqf1yKcPJRmidC0RF_5ft7KCCySDyEAwACUTUr1GfmGCV6cixsrbmTOSP_GanAdzwcKwXFpA2AdHUGovh1ARCS96qN5Rl_z3PyRg0R0XNyg6-AbWg1LOJbZW9GXiEvyuUHpSZds2VMToiH8HOJ77kC6U3ss30FnIrDhkAgRU7mVL5B0ulck_SfnNdDo2QekePBCWP5BfSaa3NO4qW4MLkqc-ld7b0qaoWHJhAU-wl5gNrpBr40zePbo2zDHpTkxy26g1QDzm24F38LNprtEpeg1JvUZrZ1TlzfJiSXru8xn1LX-GJis_E8XD4EQSNZmAYs4HLZDLXh-JmoMn6dU7h-v0Bpw6J9SHkhCUJOl6dGWtBL9_yJg9N8ZkjCuKrg3G75ATakPydMjo_LT7IrLK_c4d0ANYSkYyMQ44gOQMZ-mBOyYGg2RP2cyjAYRLtKTusHeB72Ph3UKMelrMGFtStvlyFUesF8y9gCH5TwW_aFjJdsErGrlX6LWUJEnOVUhPegLIf8LmHkS3h02nWHcCaVEiDvDzHDpLeKMCTJraUVVkN6TMrPUYOzxEf4aH3K5sC-oh-GwFFAGlLEDsuxp3_xaA6VyPyUESES-NqdIzrEEEhpfe1GragS4lD7v4dnopbTvDuZ4pMllfeSKKqZ8QTDrAksNCW3irRN1dwMuXiITsKXqSmrYPyosWmbyTqG3YNkgbmI4jXh2bRiVHTfZ6k8loYlqjy8FfD4zBYD_dNDEsMXLNZsqOyd5l7-ep9WY0tiajd9Pzy741HJ32NtiFxyHsE9AuhG87Yk5tLjHQlRfWbIC8V-90ao3DWr3VqDUPGoB4lYBF8WR2lVgKUIaig4WQEYuCwzEBJnulWZv78TIodE-JcgECi-xFcmPu-smlheyWrhjHpBAhTtmSk73M9l5v29x-MSwX-pfMh5qqyd-K0frTFqiiKBC2bvUsqkwAx62ufFvOiKQJ_EjsVWx5WMY8HVS09VgGN8pwkvJmAW-wZyRfcwdFmufLZRzRmS89sAtaDeLVM0jqGcn02vzWPJRcxNCHgN-zzyjoBBSE7TiUTAG5aIegHmUoVQgLj2vDoeGCOapS-xa6AWIWOtPK8zkGh_5Fjxjpdymp1AMxYF15IeS9YXdMTPCNGb9_hsjy0At3SwVhOPQh8YCeYfU6-UbynABUqVdNj4VIejIC24BFCKNMZoVqSF-Ud86NoVLResTXrXwoUgj6eh70GzWMlPmpCjEnPXChMy8YrbZKIIA4zy8E4HwG1cQtnXk-sIYLrhdwfC4LAWtDmV1B_mk1JnFBMCNwzuT9Lwgzm9enDrvkgQelkSy3E6cdZktSSU3SZwEIB8r5OYuknuqtkIw7rWekZH3de4tXZ5WXz-fzIv2B-i6Jn7wlphfcgFkMDTJkGKRfTjW7EEgqxVizGJnJSJ5Ap5iSVConLe3gqHXQ0Q7qmvanl9PMbswtMYsE_RgeFdTzw0LIyOPEmiEWTKg4tHlMzdqWmpfcYb6qboHKEL-RpABFZn0Ovr4HDdV4YEzPRpPhATj-PirZPB0_zXYzd3x5dV7aQpsA6cxa0oDO8fcCqGVxAYuo8ZS8jVnMJIK0zDPmAJiYEZ0nRdSUhjfhixAoCkNFUYLAsii0rTmENqxUxt2q2UUAEO1k_kYAj-b-l9FeeMx3ugtm36QRKI8_TeuURhT0mseeZh57mjWC2xUyMfqqjMEg8hrsYDPuQAdLqxB83LybBUFlDdnNMlQtmH0Tr6qOyG2nOF_daFkraEHQUeGsJ2s-k84zf_vwWLeW2jZ4NUgdItOA3rAFhzatYNu9wBYPK5CwZBRYu2LYjxF8CnrtycAsttjF-d4XZzw7tAAQ-Dl0MLmfJzCl3t-dDAzZX0ArgtXuYIwdr8o7L69LspvB6mbe_B8xEw-WD7KAAyfe_C1-V-YGqBiwKEccKusNTGJ0B0_bejHN5nfmpnbFRMTuDW_s08jlYlnQgHIKJwnlr0kvR_DoqONb6OFWQrLmDFo9D6sD-YGkCKVE1Ga1WaViDhZ9QJKFRq1ddX0ohZ4hmLzDVhRyAp8yEFLqaI0Z70XymU6q-tP02oUS8bxIK1UFOJyHYwgbXeJiWQz0XXQFDjo49ULofZmAmtXGeP_wjWWvsisEhcz8L4ambKsl3x3NkWF-dDa9NqDYOSBvzOEzWM9tEK5T9i4DjuUIC6q5JRqnXEAWJ5LUNeQVpIV1549px0-unkGtUNulkRFaLUgqTldymVd7W0OiD6Ra_QvZnO4gRfuJeSVRwdII7IVMmgLDL85hwUBZlC0nE1dAdYt6BVWu8NcHBr4Pej-hUGHgkA3WZvj5TE2jM6JqcW1wXPi1eXsulfCTjYx-Y07WxlMJ7Wxs9B1ob0wwEwRr85svQTHjUQSpfQsGNEPbupTjefiaT0l3KFj_YgWvD20SDrf6_u8g651Atvrb7wBke4ySSmW96ylCyf6AY-vn4PZmJ_01fp3awpT5DCxSZd5tXArtdqW_ITxZzH8OsEv98KsQpz5U8BaFbbtSK2Ir_P3Nb-NLCX1ijM8hF0Dts8OlGhsutQbqSbfaxfVmafTdQkeh4SKy2drBbvOLI8jmcCPhdrP6eKnx7fSWL2JfdnevCRYAYJH_Bw) ([`.dendrite`](diagrams/foundation_blueprint_v3.dendrite) / [`.drawio`](diagrams/foundation_blueprint_v3.drawio)), or inspect the interactive 3D Flygram ([`foundation_blueprint.flygram.json`](diagrams/foundation_blueprint.flygram.json)).
This document is the **step-by-step live demonstration playbook** designed for Cloud Architects, Customer Engineers, and Tech Leads during customer briefings or **Google Cloud Elevate / EMEA SPARK** sessions.

Every stage specifies:
1. **🖱️ Action to Perform** (exact CLI command or IDE / GCP Console action)
2. **🤖 Which Agent / GCP Service Acts Under the Hood**
3. **👀 What to Observe on Screen & 💡 Key Customer Value Pitch (GCP Value)**

---

[![GCP AI Foundation Blueprint — Enterprise Landing Zone (europe-west1)](diagrams/foundation_blueprint_v3.png)](diagrams/foundation_blueprint_v3.png)

## ⏱️ Demo Flow Overview (Duration: 10–15 min)

```mermaid
flowchart LR
    Step1["Stage 1 (2 min)\nCLI & Targets\nmake help"] --> Step2["Stage 2 (3 min)\nServerless vs\nEnterprise Profile"]
    Step2 --> Step3["Stage 3 (4 min)\nAgentic Audit\nsecops-auditor"]
    Step3 --> Step4["Stage 4 (3 min)\nM1L1 Gatekeeper\nmake verify"]
    Step4 --> Step5["Stage 5 (3 min)\nDownstream Handoff\nTerraform Outputs"]
```

---

## 🔹 Stage 1: Instant Developer Experience (`make help`)

### 1. 🖱️ Action to Perform
Open a terminal at the root of `gcp-ai-foundation-blueprint` and run:
```bash
make help
```

### 2. 🤖 What Happens Under the Hood
The self-documented `Makefile` surfaces standardized targets for formatting, validation, deployment profile simulation (`demo-light`, `demo-enterprise`), and the M1L1 Gatekeeper (`make verify`).

### 3. 👀 What to Observe & 💡 Key Customer Pitch
- **On screen**: Clean, colorized list of all operational commands in under a second.
- **💡 Key Customer Pitch**: *"An enterprise AI foundation on Google Cloud should never be a black box. With a single command, any platform engineer or security auditor can validate all 12 Terraform modules."*

---

## 🔹 Stage 2: "1 IaC Codebase, 2 Separate Workspaces" — From Serverless Dev to Sovereign Production

### 1. 🖱️ Action to Perform
Demonstrate how **Terraform Architecture Profiles** (`variables.tf` + `terraform.tfvars.example`) drive **two separate Terraform workspaces/state files** (Serverless Dev/Demo vs Sovereign GKE Production) from a single standardized IaC codebase — never hot-toggling `enable_gke` in-place on a live state:

- **Option A — Simulate the *Profile A: Lightweight / Serverless Demo* Workspace (~$30/month)**:
  ```bash
  make demo-light
  ```
- **Option B — Simulate the *Profile B: Full Enterprise Production* Workspace (Zero-Trust + GKE Autopilot + CMEK/HSM + WORM)**:
  ```bash
  make demo-enterprise
  ```

### 2. 🤖 Which GCP Services Act Under the Hood
| Profile (Dedicated Workspace) | Activated GCP Modules | Deactivated Modules (`count = 0`) |
| :--- | :--- | :--- |
| **Lightweight (`demo-light`)** | VPC + Cloud NAT (`ERRORS_ONLY`), Cloud Run v2 (Direct VPC Egress, `cpu_idle = true`), Artifact Registry, GCS UBLA/PAP, BigQuery Lakehouse + `rag_embeddings` vector table, Vertex AI (`gemini-4-argon`, `gemini-3.8-flash`, `gemini-embedding-2`), GenAI Observability (VPC flow logs excluded from BQ sink) & FinOps Budgets | GKE Autopilot (`enable_gke=false`), Private Service Access (auto-off outside GKE), Cloud Armor WAF (`enable_waf=false`), IAP Bastion (`enable_bastion=false`), Backup DR (`enable_backup_dr=false`), Cloud KMS (`enable_kms=false`), AI Governance (`enable_ai_governance=false`) |
| **Enterprise (`demo-enterprise`)** | **All 12 modules**: VPC + PSA + Cloud NAT (`ALL`) + **Cloud Secure Web Proxy (SWP)** L7 default-deny, private GKE Autopilot (`ai-workloads/ai-workload-sa`, `rag_read_only_mode = true`, CMEK, gVisor MCP sandbox), Cloud Armor OWASP Top 10 WAF (SQLi/XSS enforced), Debian 13 Bastion (CMEK + VM Backup & DR plan), Artifact Registry (immutable tags), Cloud KMS CMEK 90-day (`SOFTWARE` or `HSM`), **Model Armor Template + Project Floor Settings (`AI_PLATFORM` & `GOOGLE_MCP_SERVER`)** + `model_armor_blocks` metric/alert, Secret Manager, Agent Engine Staging, PT Smoothing Queue, **BigQuery RLS (`allowed_principals`) + Dedicated DLP Ingestion SA (`ai-ingestion-sa`)**, optional VPC-SC + `restricted.googleapis.com` private DNS (`199.36.153.4/30`, auto-enabled with VPC-SC), and WORM Backup Vault + 7-day GKE delete lock (`gke_backup_retention_locked=true`) | Cloud Run (`enable_cloudrun=false`) |

### 3. 👀 What to Observe & 💡 Key Customer Pitch
- **On screen**: `terraform plan` dynamically computes the resource graph with FinOps defaults tuned to the target workspace.
- **💡 Key Customer Pitch**: *"Standardize your platform engineering on a single Terraform codebase instantiated across two isolated workspaces: a Serverless Dev/Demo workspace (Cloud Run `cpu_idle=true`, scale-to-zero) that spins up in 2 minutes, and a dedicated Sovereign Production workspace (private GKE Autopilot, CMEK/HSM, Model Armor, VPC-SC + `restricted.googleapis.com` private DNS, WORM vaults) for regulated workloads."*

---

## 🔹 Stage 3: Live Subagent Invocation (Security & Architecture Audit)

### 1. 🖱️ Action to Perform
In **Jetski / Antigravity / Gemini CLI**, run one of the following prompts live:

- **Prompt 1 — Zero-Trust & Sovereign Compliance Audit (`secops-auditor`)**:
  > `"Invoke secops-auditor to audit modules/security-waf/, modules/security-kms/, and modules/ai-governance/ for resource-scoped IAM, SQLi/XSS enforcement, CMEK 90-day rotation, and Model Armor guardrails."`

- **Prompt 2 — Resilience & Backup DR Review (`dr-chaos-architect`)**:
  > `"Invoke dr-chaos-architect to verify that modules/backup-dr/ and modules/compute-gke/ enforce WORM retention vaults and gke_backup_delete_lock_days."`

### 2. 🤖 Which Agent Acts Under the Hood
- The main agent delegates to `.agents/agents/secops-auditor.md` (or `dr-chaos-architect.md` / `finops-advisor.md`) in **isolated Read-Only mode**.
- It inspects:
  - `modules/security-kms/main.tf` & `modules/ai-governance/main.tf`: verifies resource-scoped IAM (`google_kms_crypto_key_iam_member`, `google_secret_manager_secret_iam_member`), 90-day key rotation, and Model Armor guardrails.
  - `modules/backup-dr/main.tf`: verifies immutable **WORM** locks (`backup_minimum_enforced_retention_duration`) and GKE backup delete locks (`gke_backup_delete_lock_days`).

### 3. 👀 What to Observe & 💡 Key Customer Pitch
- **On screen**: Structured audit report with clickable file/line links.
- **💡 Key Customer Pitch**: *"Our specialized AI engineering subagents enforce Google Cloud Well-Architected and sovereign security rules on every change before deployment."*

---

## 🔹 Stage 4: Running the Automated M1L1 Gatekeeper (`make verify`)

### 1. 🖱️ Action to Perform
Run the `terraform-blueprint-validation` verification script:
```bash
make verify
```

### 2. 🤖 Which Skill Acts Under the Hood
The **[`terraform-blueprint-validation`](../.agents/skills/terraform-blueprint-validation/SKILL.md)** skill executes 4 deterministic checks:
1. `terraform fmt -check -recursive`
2. `terraform validate` across root, all 12 child modules, and examples
3. Static security & hygiene assertions (no unauthenticated public Cloud Run exposure, `public_access_prevention = "enforced"`, mandatory WORM retention locks, `projectOwners` BigQuery syntax, zero local workstation links, and **zero 2D Dendrite / 3D Flygram drift via `make diagrams-check`**)
4. Offline mocked Terraform unit tests (**14 tests** via `terraform test`), complemented on the Go app by `make go-test` (`go vet` + **9 `go test -race` tests**)

### 3. 👀 What to Observe & 💡 Key Customer Pitch
- **On screen**: All 4 stages pass (`✅ All checks passed`).
- **💡 Key Customer Pitch**: *"Following the Google Cloud Elevate M1L1 pattern, AI assists with authoring, while deterministic scripts ('Code as Gatekeeper') mathematically certify compliance before any commit."*

---

## 🔹 Stage 5: Handoff to Downstream AI Applications (`outputs.tf`)

### 1. 🖱️ Action to Perform
Inspect the Terraform outputs consumed by the two live demo applications:
```bash
terraform output
```

### 2. 🤖 What Happens Under the Hood
[`outputs.tf`](../outputs.tf) exports:
- `cloudrun_service_uri`, `cloudrun_https_url`, `cloudrun_lb_backend_service_id`, `artifact_registry_repository_url`, `rag_bucket_name` & `bigquery_vector_table_fqn` ➔ consumed by **`app-rag-comparison`** (`https://rag.<your-domain>.demo.altostrat.com`)
- `gke_cluster_name`, `gke_get_credentials_command`, `gke_kubernetes_namespace` (`ai-workloads`), `lakehouse_dataset_id`, `ingestion_service_account_email`, `vector_rls_admin_policy_id`, `swp_gateway_id`, `kms_crypto_key_id`, `model_armor_template_name`, `model_armor_floor_setting_name`, `agent_engine_staging_bucket_url`, `pt_smoothing_queue_id`, `restricted_dns_zone_name` & `agentic_platform_config` ➔ consumed by **`civiclens`** (`https://civiclens.<your-domain>.demo.altostrat.com`)
