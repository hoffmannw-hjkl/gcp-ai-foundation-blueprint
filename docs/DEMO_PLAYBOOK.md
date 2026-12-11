# 🎬 Guide de Démonstration Pas-à-Pas — `gcp-ai-foundation-blueprint`

> 🌐 **[Read this Demo Playbook in English 🇬🇧](DEMO_PLAYBOOK-EN.md)** | 🏠 **[Retour au README Principal](../README.md)** | 🗺️ **[Schémas Dendrite v3.3 & Draw.io](architecture-gcpdraw.md)**


> 🎨 **Architecture Interactive Dendrite v3.3 (Bento Matrix 16:9) & 3D Flygram** : Vous pouvez basculer sur l'onglet **`🗺️ Schéma Interactif Dendrite v3.3`** directement dans la modale **`🏗️ Architecture GCP (X-Ray)`** de l'application, ouvrir la vue plein écran dans [**Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVrrctpIFv7PU3Qx2ZRdA1gIsMFVuzUyxsRlMAQRe3ayKVUjtUBroWZbki-ZTdU-xL7L_t9H2SfZc7p14-LYTjKZSVEBult9vnO_YMECh4mRgP-OScAdFlZdT4RRyfEEsyOPB8fE4XdByeZBGJG-vTrxY0b-TMo_1OlRg7XL-U5fMBaoLdZmDZZu9ZZMUN-ZMurLXc3pNNvZg6dU3Jg-jdSluqbX9Wa6Z8azKbuP5E7LPWwcZk91qXBOOMKWmw51bKalmydxaEaC36grG41mvdXKrxQutdn1wksouvJfuWRGDz4jP_UXHE79WnI93z8mkaBBuKKCBVGFhPLOa8-JFsdEqxCXB1GX-1xsnFtRx_GCOZwpfUqvNYSNFO0oFmzCeU4BALRd6jrl9P7kxvIPtu4cua3yBt16rVUhM8n5hDpeHMLSYaWU0dT1CpnTFay21xCCHOym1myU1arpfWTqsE9nzL9m3nwRHcPFvlMpeTaqvdznfO6zrs9jRIeLyVPtnK8xE96SRUz8wgNWYIq1Xc1l20y16azptp_DlF5gCnlRTB2uMfUqM54iV_XWDq5yyL17Zsdo2RuQXRus9nAbsntIGe38rpD7_JaJgAY22xTzodtkdIeY63an8yzb2Y25-fWYJyzksdhC7DL3CDx1W8oO0zuN31XKY0btBYScvuDxas1BnYbd3oTsAAUW7BW26_r-Jvwt8FoRfDMFrz0HfOPzJoLBdwd4mzHqbFl1Bj7brjdfCF7_huCN5YyJXZLvsCY9elzy6faLwWeS178BeDviAvMRAL9LqLeBwCI5fQgGqxh6VUw-G0y9yjPaU6y04b7dmMN4dlbYSdKnOp7zkpxKFrTaLq-olCJ40vC9OWYCn7kRiBmXrtK1pec4PkR4mS3GPPRUsZCeLaaLQkpEawkXFEoKTJoxK3if4E5sR5uCbP9hBYly-2OKsg883NGHN_EskeaMhvB0UcSVVMI6ukAq4SNtU5hJwbchSX1NEs2dcshRN7Qiah1wypzwk6ovLFlgWMa5dcbjwKHIu4U0V8ILsE6KvMhnWTlC5HFinJP8OMmP_-9f_wYS1SEwCmcHNECqRNLbY7HgK1a9Y2FU3y-XQhTW8XZpVvLpA49BGksaCe--BFUdBWN5Xyp_rJPCC_RV_tgg-NLVS640SeFVLn0ohSAEfL5cr2ltV4BCC5-0Wqf1yKcPJRmidC0RF_5ft7KCCySDyEAwACUTUr1GfmGCV6cixsrbmTOSP_GanAdzwcKwXFpA2AdHUGovh1ARCS96qN5Rl_z3PyRg0R0XNyg6-AbWg1LOJbZW9GXiEvyuUHpSZds2VMToiH8HOJ77kC6U3ss30FnIrDhkAgRU7mVL5B0ulck_SfnNdDo2QekePBCWP5BfSaa3NO4qW4MLkqc-ld7b0qaoWHJhAU-wl5gNrpBr40zePbo2zDHpTkxy26g1QDzm24F38LNprtEpeg1JvUZrZ1TlzfJiSXru8xn1LX-GJis_E8XD4EQSNZmAYs4HLZDLXh-JmoMn6dU7h-v0Bpw6J9SHkhCUJOl6dGWtBL9_yJg9N8ZkjCuKrg3G75ATakPydMjo_LT7IrLK_c4d0ANYSkYyMQ44gOQMZ-mBOyYGg2RP2cyjAYRLtKTusHeB72Ph3UKMelrMGFtStvlyFUesF8y9gCH5TwW_aFjJdsErGrlX6LWUJEnOVUhPegLIf8LmHkS3h02nWHcCaVEiDvDzHDpLeKMCTJraUVVkN6TMrPUYOzxEf4aH3K5sC-oh-GwFFAGlLEDsuxp3_xaA6VyPyUESES-NqdIzrEEEhpfe1GragS4lD7v4dnopbTvDuZ4pMllfeSKKqZ8QTDrAksNCW3irRN1dwMuXiITsKXqSmrYPyosWmbyTqG3YNkgbmI4jXh2bRiVHTfZ6k8loYlqjy8FfD4zBYD_dNDEsMXLNZsqOyd5l7-ep9WY0tiajd9Pzy741HJ32NtiFxyHsE9AuhG87Yk5tLjHQlRfWbIC8V-90ao3DWr3VqDUPGoB4lYBF8WR2lVgKUIaig4WQEYuCwzEBJnulWZv78TIodE-JcgECi-xFcmPu-smlheyWrhjHpBAhTtmSk73M9l5v29x-MSwX-pfMh5qqyd-K0frTFqiiKBC2bvUsqkwAx62ufFvOiKQJ_EjsVWx5WMY8HVS09VgGN8pwkvJmAW-wZyRfcwdFmufLZRzRmS89sAtaDeLVM0jqGcn02vzWPJRcxNCHgN-zzyjoBBSE7TiUTAG5aIegHmUoVQgLj2vDoeGCOapS-xa6AWIWOtPK8zkGh_5Fjxjpdymp1AMxYF15IeS9YXdMTPCNGb9_hsjy0At3SwVhOPQh8YCeYfU6-UbynABUqVdNj4VIejIC24BFCKNMZoVqSF-Ud86NoVLResTXrXwoUgj6eh70GzWMlPmpCjEnPXChMy8YrbZKIIA4zy8E4HwG1cQtnXk-sIYLrhdwfC4LAWtDmV1B_mk1JnFBMCNwzuT9Lwgzm9enDrvkgQelkSy3E6cdZktSSU3SZwEIB8r5OYuknuqtkIw7rWekZH3de4tXZ5WXz-fzIv2B-i6Jn7wlphfcgFkMDTJkGKRfTjW7EEgqxVizGJnJSJ5Ap5iSVConLe3gqHXQ0Q7qmvanl9PMbswtMYsE_RgeFdTzw0LIyOPEmiEWTKg4tHlMzdqWmpfcYb6qboHKEL-RpABFZn0Ovr4HDdV4YEzPRpPhATj-PirZPB0_zXYzd3x5dV7aQpsA6cxa0oDO8fcCqGVxAYuo8ZS8jVnMJIK0zDPmAJiYEZ0nRdSUhjfhixAoCkNFUYLAsii0rTmENqxUxt2q2UUAEO1k_kYAj-b-l9FeeMx3ugtm36QRKI8_TeuURhT0mseeZh57mjWC2xUyMfqqjMEg8hrsYDPuQAdLqxB83LybBUFlDdnNMlQtmH0Tr6qOyG2nOF_daFkraEHQUeGsJ2s-k84zf_vwWLeW2jZ4NUgdItOA3rAFhzatYNu9wBYPK5CwZBRYu2LYjxF8CnrtycAsttjF-d4XZzw7tAAQ-Dl0MLmfJzCl3t-dDAzZX0ArgtXuYIwdr8o7L69LspvB6mbe_B8xEw-WD7KAAyfe_C1-V-YGqBiwKEccKusNTGJ0B0_bejHN5nfmpnbFRMTuDW_s08jlYlnQgHIKJwnlr0kvR_DoqONb6OFWQrLmDFo9D6sD-YGkCKVE1Ga1WaViDhZ9QJKFRq1ddX0ohZ4hmLzDVhRyAp8yEFLqaI0Z70XymU6q-tP02oUS8bxIK1UFOJyHYwgbXeJiWQz0XXQFDjo49ULofZmAmtXGeP_wjWWvsisEhcz8L4ambKsl3x3NkWF-dDa9NqDYOSBvzOEzWM9tEK5T9i4DjuUIC6q5JRqnXEAWJ5LUNeQVpIV1549px0-unkGtUNulkRFaLUgqTldymVd7W0OiD6Ra_QvZnO4gRfuJeSVRwdII7IVMmgLDL85hwUBZlC0nE1dAdYt6BVWu8NcHBr4Pej-hUGHgkA3WZvj5TE2jM6JqcW1wXPi1eXsulfCTjYx-Y07WxlMJ7Wxs9B1ob0wwEwRr85svQTHjUQSpfQsGNEPbupTjefiaT0l3KFj_YgWvD20SDrf6_u8g651Atvrb7wBke4ySSmW96ylCyf6AY-vn4PZmJ_01fp3awpT5DCxSZd5tXArtdqW_ITxZzH8OsEv98KsQpz5U8BaFbbtSK2Ir_P3Nb-NLCX1ijM8hF0Dts8OlGhsutQbqSbfaxfVmafTdQkeh4SKy2drBbvOLI8jmcCPhdrP6eKnx7fSWL2JfdnevCRYAYJH_Bw) ([`.dendrite`](diagrams/foundation_blueprint_v3.dendrite) / [`.drawio`](diagrams/foundation_blueprint_v3.drawio)) ou inspecter la topologie 3D ([`foundation_blueprint.flygram.json`](diagrams/foundation_blueprint.flygram.json)).
Ce document est le **conducteur de démonstration pas-à-pas** destiné aux Architectes Cloud, Customer Engineers et Tech Leads lors d'une présentation client ou d'une session **Google Cloud Elevate / EMEA SPARK**.

Chaque étape précise :
1. **🖱️ Action à réaliser** (commande exacte ou action dans l'IDE / Console GCP)
2. **🤖 Quel Agent / Service GCP entre en action** (sous le capot)
3. **👀 Ce qu'il faut observer & 💡 Message clé client (Valeur GCP)**

---

[![GCP AI Foundation Blueprint — Enterprise Landing Zone (europe-west1)](diagrams/foundation_blueprint_v3.png)](diagrams/foundation_blueprint_v3.png)

## ⏱️ Vue d'Ensemble du Scénario (Durée : 10 à 15 min)

```mermaid
flowchart LR
    Step1["Étape 1 (2 min)\nCatalogue & Commandes\nmake help"] --> Step2["Étape 2 (3 min)\nProfil Serverless vs\nProfil Enterprise"]
    Step2 --> Step3["Étape 3 (4 min)\nAudit Agentique\nsecops-auditor"]
    Step3 --> Step4["Étape 4 (3 min)\nGatekeeper M1L1\nmake verify"]
    Step4 --> Step5["Étape 5 (3 min)\nHandoff Applicatif\nOutputs Terraform"]
```

---

## 🔹 Étape 1 : Découverte Instantanée & Expérience Développeur (`make help`)

### 1. 🖱️ Action à réaliser
Ouvrir un terminal à la racine du dépôt `gcp-ai-foundation-blueprint` et exécuter :
```bash
make help
```

### 2. 🤖 Ce qui se passe sous le capot
Le `Makefile` auto-documenté expose les commandes standardisées d'inspection, de simulation (`demo-light`, `demo-enterprise`) et le Gatekeeper M1L1 (`make verify`).

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **À l'écran** : La liste claire des commandes apparaît en moins d'une seconde.
- **💡 Message clé client** : *« Une fondation IA d'entreprise sur Google Cloud ne doit pas être une boîte noire. En une seule commande, n'importe quel ingénieur plateforme ou auditeur sécurité peut valider l'intégralité des 12 modules Terraform. »*

---

## 🔹 Étape 2 : Modularité « 1 Codebase IaC, 2 Workspaces Séparés » — Du Dev Serverless à la Prod Souveraine

### 1. 🖱️ Action à réaliser
Montrer comment les **Profils Terraform** (`variables.tf` + `terraform.tfvars.example`) permettent de déployer **deux workspaces/états Terraform distincts** (Dev/Démo Serverless vs Production Souveraine GKE) à partir d'un seul socle IaC standardisé, sans jamais basculer `enable_gke` à chaud sur un même état live :

- **Option A — Simuler le Workspace *Profil A : Lightweight / Serverless Demo* (~30 $/mois)** :
  ```bash
  make demo-light
  ```
- **Option B — Simuler le Workspace *Profil B : Full Enterprise Production* (Zero-Trust + GKE Autopilot + CMEK/HSM + WORM)** :
  ```bash
  make demo-enterprise
  ```

### 2. 🤖 Quels Services GCP entrent en action
| Profil (Workspace Dédié) | Briques GCP Activées | Briques Désactivées (`count = 0`) |
| :--- | :--- | :--- |
| **Lightweight (`demo-light`)** | VPC + Cloud NAT (`ERRORS_ONLY`), Cloud Run v2 (Direct VPC Egress, `cpu_idle = true`), Artifact Registry, GCS UBLA/PAP, BigQuery Lakehouse + table vectorielle `rag_embeddings`, Vertex AI (`gemini-4-argon`, `gemini-3.8-flash`, `gemini-embedding-2`), Observabilité GenAI (flow logs exclus du sink BQ) & FinOps Budgets | GKE Autopilot (`enable_gke=false`), Private Service Access (auto-off hors GKE), Cloud Armor WAF (`enable_waf=false`), Bastion IAP (`enable_bastion=false`), Backup DR (`enable_backup_dr=false`), Cloud KMS (`enable_kms=false`), AI Governance (`enable_ai_governance=false`) |
| **Enterprise (`demo-enterprise`)** | **Les 12 modules** : VPC + PSA + Cloud NAT (`ALL`) + **Cloud Secure Web Proxy (SWP)** L7 default-deny, GKE Autopilot privé (`ai-workloads/ai-workload-sa`, `rag_read_only_mode = true`, CMEK, sandbox gVisor MCP), Cloud Armor WAF OWASP Top 10 (SQLi/XSS enforcés), Bastion Debian 13 (CMEK + plan Backup & DR VM), Artifact Registry (tags immuables), Cloud KMS CMEK 90j (`SOFTWARE` ou `HSM`), **Model Armor Template + Floor Settings projet (`AI_PLATFORM` & `GOOGLE_MCP_SERVER`)** + métrique/alerte `model_armor_blocks`, Secret Manager, Agent Engine Staging, PT Smoothing Queue, **BigQuery RLS (`allowed_principals`) + SA dédié d'ingestion DLP (`ai-ingestion-sa`)**, VPC-SC + DNS privé `restricted.googleapis.com` (`199.36.153.4/30`, auto-activé avec VPC-SC) et Backup DR WORM + GKE Delete Lock 7j (`gke_backup_retention_locked=true`) | Cloud Run (`enable_cloudrun=false`) |

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **À l'écran** : Le `terraform plan` ajuste dynamiquement le graphe de ressources sans erreur de dépendance ni coût inutile au repos.
- **💡 Message clé client** : *« Vous standardisez votre usine IaC sur un unique référentiel Terraform instancié dans deux workspaces séparés : un workspace Dev/Démo Serverless (Cloud Run `cpu_idle=true`, scale-to-zero) pour prototyper en 2 minutes, et un workspace Production Souveraine isolé (GKE Autopilot privé, CMEK/HSM, Model Armor, VPC-SC + DNS `restricted.googleapis.com`, coffres WORM) pour vos données régulées. »*

---

## 🔹 Étape 3 : Invocation des Sous-Agents Spécialisés (Audit Sécurité & Architecture)

### 1. 🖱️ Action à réaliser
Dans **Jetski / Antigravity / Gemini CLI**, copier-coller l'un des prompts suivants devant le client :

- **Prompt 1 — Audit Zero-Trust & Conformité Souveraine (`secops-auditor`)** :
  > `"Invoke secops-auditor to audit modules/security-waf/, modules/security-kms/, and modules/ai-governance/ for resource-scoped IAM, SQLi/XSS enforcement, CMEK 90-day rotation, and Model Armor guardrails."`

- **Prompt 2 — Revue Résilience & Backup DR (`dr-chaos-architect`)** :
  > `"Invoke dr-chaos-architect to verify that modules/backup-dr/ and modules/compute-gke/ enforce WORM retention vaults and gke_backup_delete_lock_days."`

### 2. 🤖 Quel Agent entre en action sous le capot
- L'agent principal lit `.agents/agents/secops-auditor.md` (ou `dr-chaos-architect.md` / `finops-advisor.md`) en **mode isolé Read-Only**.
- Il inspecte :
  - `modules/security-kms/main.tf` & `modules/ai-governance/main.tf` : vérifie les attributions IAM scopées à la ressource (`google_kms_crypto_key_iam_member`, `google_secret_manager_secret_iam_member`), la rotation 90j et la configuration Model Armor.
  - `modules/backup-dr/main.tf` : vérifie le verrouillage immuable **WORM** (`backup_minimum_enforced_retention_duration`) et le verrou de suppression GKE (`gke_backup_delete_lock_days`).

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **À l'écran** : Le sous-agent produit un rapport d'audit structuré avec des liens cliquables vers les lignes exactes du code Terraform.
- **💡 Message clé client** : *« Nos agents IA d'ingénierie connaissent les exigences ANSSI / SecNumCloud et le Google Cloud Well-Architected Framework. Ils auditent chaque Pull Request avant même le déploiement. »*

---

## 🔹 Étape 4 : Exécution du Gatekeeper Automatisé M1L1 (`make verify`)

### 1. 🖱️ Action à réaliser
Lancer le script de vérification du skill `terraform-blueprint-validation` :
```bash
make verify
```
*(ou directement `./.agents/skills/terraform-blueprint-validation/scripts/verify.sh`)*

### 2. 🤖 Quel Skill entre en action sous le capot
Le skill **[`terraform-blueprint-validation`](../.agents/skills/terraform-blueprint-validation/SKILL.md)** exécute 4 étapes déterministes :
1. `terraform fmt -check -recursive` (conformité du style HCL).
2. `terraform validate` sur la racine, les 12 sous-modules et les exemples.
3. Un scan de sécurité statique vérifiant l'absence d'exposition Cloud Run non authentifiée, `public_access_prevention = "enforced"`, la présence des verrous WORM, la syntaxe BigQuery `projectOwners`, l'absence de liens locaux poste de travail et la **synchronisation zéro dérive des diagrammes 2D Dendrite & 3D Flygram (`make diagrams-check`)**.
4. La suite complète de **14 tests unitaires Terraform mockés** (`terraform test`), complétée côté applicatif par `make go-test` (`go vet` + **9 tests `go test -race`**).

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **À l'écran** : Les 4 étapes passent au vert (`✅ All checks passed`).
- **💡 Message clé client** : *« Selon le framework Google Cloud Elevate M1L1, l'IA génère ou modifie l'infrastructure, mais c'est un script déterministe ("Code as Gatekeeper") qui certifie mathématiquement la conformité avant tout `git commit`. »*

---

## 🔹 Étape 5 : Passerelle vers les Applications IA (`outputs.tf`)

### 1. 🖱️ Action à réaliser
Afficher les sorties Terraform qui alimentent directement les deux démonstrateurs applicatifs (`app-rag-comparison` et `civiclens`) :
```bash
terraform output
```

### 2. 🤖 Ce qui se passe sous le capot
Le fichier [`outputs.tf`](../outputs.tf) expose :
- `cloudrun_service_uri`, `cloudrun_https_url`, `cloudrun_lb_backend_service_id`, `artifact_registry_repository_url`, `rag_bucket_name` & `bigquery_vector_table_fqn` ➔ utilisés par **`app-rag-comparison`** (`https://rag.<votre-domaine>.demo.altostrat.com`)
- `gke_cluster_name`, `gke_get_credentials_command`, `gke_kubernetes_namespace` (`ai-workloads`), `lakehouse_dataset_id`, `ingestion_service_account_email`, `vector_rls_admin_policy_id`, `swp_gateway_id`, `kms_crypto_key_id`, `model_armor_template_name`, `model_armor_floor_setting_name`, `agent_engine_staging_bucket_url`, `pt_smoothing_queue_id`, `restricted_dns_zone_name` & `agentic_platform_config` ➔ utilisés par **`civiclens`** (`https://civiclens.<votre-domaine>.demo.altostrat.com`)

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **💡 Transition vers la suite de la démo** : *« Maintenant que notre fondation réseau, sécurité et Data/IA est posée, voyons comment nos deux applications métiers — le comparateur RAG Agentique sur Cloud Run et l'observatoire des finances publiques CivicLens sur GKE Autopilot — l'exploitent en temps réel. »*
