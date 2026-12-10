# 🎬 Guide de Démonstration Pas-à-Pas — `gcp-ai-foundation-blueprint`

> 🌐 **[Read this Demo Playbook in English 🇬🇧](DEMO_PLAYBOOK-EN.md)** | 🏠 **[Retour au README Principal](../README.md)** | 🗺️ **[Schémas Dendrite v3.3 & Draw.io](architecture-gcpdraw.md)**


> 🎨 **Architecture Interactive Dendrite v3.3 (Bento Matrix 16:9)** : Vous pouvez basculer sur l'onglet **`🗺️ Schéma Interactif Dendrite v3.3`** directement dans la modale **`🏗️ Architecture GCP (X-Ray)`** de l'application, ou l'ouvrir plein écran dans [**Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVr9UuNGEv_fTzHlbLbYik1s2YCh6q4izEd8QHAwWa6yt6UaSyN7gqxxRhLgzVF1D3Hvcv_fo9yTXPdIGo0ls8a7ZJMtF8gzo_7uX3cPK1noMXkp4ccBCYXHoqbPZRTXPC6ZG3MRHhBP3Ic1V4RRTE7d-WGQMPIXUv-qTfc6rFcvdk4lY2G6xXqsw_Kt4xmTNPCuGQ3Ubsvb7_b0i0dU3o4CGqdErZbVtrr53igZX7OHWO3s-LudXf1Wn0rvUKDYatOjnsta-eZhEo1iKW5Tkp1Ot72zU5CUPnXZzZRnHH31r14bxYuAke9OpwJO_VbzeRAckFjSMJpTycK4QSJF84Z78fSAtBrEF2HcF4GQpXNz6nk8nMCZ2mNO1pYucnTjRLIrIQoOIEDPp75Xz-lnFOtfuZa35-_US3zb2zsNMlaaX1GPJxEs7TZqmqdlNciEzmG1tyQh2MHttrqdero64h9YejigYxbcMD6ZxgdAOPAaNe6i2-unQkwC1g9EgtLhYvZWr9BryCSfsZjJn0XIDKVYz2_5rKpUj467fu85SlmGUqhLqtTuklKvdPCYWrV3VmhViHz8wNwEI7sksu9C1O5WRfZ3KaP7f6jIp-KOyZCGLiubedfvMrrCzG13f_9ZsbNa5u7ny3zFIpHIisQ-8_cgU6tW9pi13_lDrTxk1J0C5JxKkcyXEtTruL2yyB5wYOGWsd223pTFrwjfMoXv5sK3niN85-MhguC7QniXMepVoloLr7fb3Q2Ft15QeHs2ZnKV5fdZl-49bfl8e2PhteWtFxDejYXEegSC32fce8Bgmp3ehYBNFXplFp-SUq-KirZOlR7QWy1zlIxPjJ2sfKbHC12yU9lCa3tVVjRqMbxpB3yClSBgfgxmxqW3-dqMe14ACK-qxVBEPG0W8rNmuTBKIkZLNKXQUmDRTJiRfVJ4iRuXDdn70xoS7fbnNOUp6HBPF98n48yaYxrB26aJG7mFrZYRqnutsjGzhq9kSWvJEt2Vdiik7rRMqS2QU9WE79L-wlENhmMPnBORhB5F3R3kOZc8xD4p5nHAdDtC1HFiD0hxnBTH__evfwOL5gUoCmfPaYhcieK3xRIp5qx5z6K4_aZei9BYB9XWrBbQhUjAGjMaS_5Qg66OQrC8q9U_tInxAX_VP3QIfqz0o1a6xPjUa-9rERgB36-3t1s9X4JDjafW9v7OE0_vawqirFZmLvzZdnTDBZZBycAwIIo2Unub_MykaF7LBDtvb8JI8cZrMggnkkVRvTYF2IdESN1ej6AjkjxeNO-pT_77HxKy-F7IWzQdfIPoQSsXFltq-rS5pLg3Wk-axrYLHTEm4i8gDvcX-ULtnfoFPouYk0RMgoHqx3qJ_IRLdfJPUv_--no4AqdzeCGqvye_Ee23HHfTWAMC2VuPtXeuiikqZ0I6oBPsZWGDK-TGPlG0L2_s0ZBcizmELBhn9OM5__bvo9ESFzNniM6ZXc1T0VVkFeNJIMY0cIIxBqx6JqkG54eKpR0uXDAncLugIZ0wj4xG52sZtvdLDM8F9Q5pAB0h-Egx5nTuzKV4WGhdB_aQDHFFMTai4nJw1Cd2Ek834pum38ADP0CkaJ5ZcMAB5Gd7Mw7pmAUM8j1iY05DgEuyhSKQYTIOuEsGwzfrzYwIl2stZvMkZsfhhIcMmT8aWdFxsm0jJzpFTljbYAd-hyNmfu41uWITDpi2KKeCihyZhBj4E5gg4ReVELrUjZtSv5OLvTRLrMgE6xmZcDd3Heh74NkJKYqQCwsY93bY_0f4OsO8H-zr1KRqNMc9cqzSmXxLhiMb7akFWy4B2oxvuYwTGmQcstGuBlO_K_k882MfBBQzRf6ex1Ntuwx_bdcFlg29PGLyjrvFOkCuIa_2U2Z58DOUcBZBfTGlxaEbS2dqP1cEySw0ZpHMhGB7FrvTjCIyZhJoRRlRo1bkK_YBKY6RIzYTZEt7-HXVs29MkDOmAR2TXSyXKxDPWu_nFJOAsXNn6SS9AjnurNVuXZ-ee71lWABqKjFzvRzQC_bs7GsR9IqfcG-hKHwD3mI0hL57YF-sZ9krECEnW1At0vIsgY4eygj7iHMOwTk42ELzEZKzXgSuSYOkCYn3tCc8Gk2Zl_Y8L-EXYObQJBZzHghMv9OzY0TH9LuyVB7qP-D9GBjsZrCRa4Cg8gqW1ACA2-Egff0m-0YKSAVWZ2yhQlVh9KYOwfPKB8vwaDnF_YGBkFaBkJ1tBJviVIOMro4hP054eDmvdAuUNycFQQBIMYbCe0fHPAA1cMHnocD3dH4v3V-swsn1fsqSXjI79E4U_Q0wpEw-z8aZCDl0EaozzTLyQi8ph4zOLyOwxM7DA7EDJiGHsOV8RovQXU5Nk6xuUAIxmZi8z9PvaaeQeDwmIx7ekliQQz75MWGQYxsz1jSBa-oXZ5xAXxhrrocwU-VcU4-TndbXUFT21c92q_X15mw10SIWdbKfJvCqpDyIDFQooGApFI0gMm84nnJ0q-LoGSRtkLaCwOUCv5GsX1OpDZATQ1_8yzao-jeQaQzpcQvPo6Pheq07hdaKctEIQksNxcqZqS4POY_UQtb2pcwROEUILWK6h9DSvzg-24ht-qqm-pj2E5HrTACxsOIP-81Rn2xdqvJOgzcp9stFE0tPMRt8Qy7a5-3NWE85C7z-lLm3OewUoNN1jmhMwZUF4HQLwOluE9yGxLIHZXiBmY42AWP8Yr4DSNEjyu0sSocS9zaZNz1ZBIh541ga4hoYJjBj4O2HHseyWaz49f6p-SUPYEhgMDMA0Dm9ZVMBg4sRwMehKxfzGFr6TLW-kPMkItlbxsBp3nZ9ctVyIwfIQi5DFS9yOWeGTv7p8NwGv76FoQiMiMm4vphYy1msyUFcjfnkV4QgJwDl4YCGJJVH2HKgr0B9bZyNildBrggkED1mDzYfBjT2hZwZ1s7Hp1MWQpC9JsdgVHXFED096L-E3e-USM6EwaDDsbirB5JLqIyRrXUBRTrbPXISQMfyDFsYHYMiUNB81HwZqonBptVVHFNxmixfbVob-doemLxy60M-cZy7XYz4s5kJ1n2MdAFmP-IRDHuAH1fMRcxevLC50zoJOa8j_OxilKIk6r3fah7RBYGuiVyJWIHFRooDsTS2FZo4nnSgSZthNKoFVPBKMbq5vLqAXMLe8IgFgJhQqwH21g_QlonUCsFgEoKq4PWVhkW_VrkReU-azb-S8lUGcnTXXM6RFAft0J2qoicRWfHSkUqo-3o5u14Eqe7Qp-DGOV61M8hy8PkhhSYBb5RgbYzPJ-nVq2aaLi7dkhp_Wq1ewmT66BuS31mTpduYjLe-JPkCvEvXdZkES9cVnyLFWMQwnVfFgHml6kt1F31gXv6scLD1yQ5evrnINKyM5V_A1isFqYygX0CQ6i1HbpXlucUURf9vhcrfPnvlYfdz8jqPhWuAL4jItNBW5UqlrXbqJeOpZnyVwJ-fNEZ6pMJUuy5TGON_l_w-yZPxJ_ZwsCJ7OqXsWRJnbQat0rfc9HwxlDBno6qi3U-GifIdRKZnub14boR9NCU-SXFsJ6DUY42HKPw_) ([`.dendrite`](diagrams/foundation_blueprint_v3.dendrite) / [`.drawio`](diagrams/foundation_blueprint_v3.drawio)).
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
| **Enterprise (`demo-enterprise`)** | **Les 12 modules** : VPC + PSA + Cloud NAT (`ALL`), GKE Autopilot privé (`ai-workloads/ai-workload-sa`, CMEK), Cloud Armor WAF OWASP Top 10 (SQLi/XSS enforcés), Bastion Debian 13 (CMEK + plan Backup & DR VM), Artifact Registry (tags immuables), Cloud KMS CMEK 90j (`SOFTWARE` ou `HSM`), Model Armor + métrique/alerte `model_armor_blocks`, Secret Manager, Agent Engine Staging, PT Smoothing Queue, VPC-SC + DNS privé `restricted.googleapis.com` (`199.36.153.4/30`, auto-activé avec VPC-SC) et Backup DR WORM + GKE Delete Lock 7j (`gke_backup_retention_locked=true`) | Cloud Run (`enable_cloudrun=false`) |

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
3. Un scan de sécurité statique vérifiant l'absence de `allow_unauthenticated = true`, `public_access_prevention = "enforced"`, la présence des verrous WORM, la syntaxe BigQuery `projectOwners` et l'absence de liens locaux poste de travail.
4. La suite complète de tests unitaires Terraform mockés (`terraform test`), complétée côté applicatif par `make go-test` (`go vet` + `go test -race`).

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **À l'écran** : Les 3 étapes passent au vert (`✅ All checks passed`).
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
- `gke_cluster_name`, `gke_get_credentials_command`, `gke_kubernetes_namespace` (`ai-workloads`), `lakehouse_dataset_id`, `kms_crypto_key_id`, `model_armor_template_name`, `agent_engine_staging_bucket_url`, `pt_smoothing_queue_id`, `restricted_dns_zone_name` & `agentic_platform_config` ➔ utilisés par **`civiclens`** (`https://civiclens.<votre-domaine>.demo.altostrat.com`)

### 3. 👀 Ce qu'il faut observer & 💡 Message clé client
- **💡 Transition vers la suite de la démo** : *« Maintenant que notre fondation réseau, sécurité et Data/IA est posée, voyons comment nos deux applications métiers — le comparateur RAG Agentique sur Cloud Run et l'observatoire des finances publiques CivicLens sur GKE Autopilot — l'exploitent en temps réel. »*
