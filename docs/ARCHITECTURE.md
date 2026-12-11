# Architecture Deep-Dive & Guide de Référence 🏛️

Ce document décrit en profondeur les choix d'architecture, la matrice de conformité aux contraintes **Google Cloud Argolis**, ainsi que les stratégies d'optimisation des coûts (**FinOps**) intégrées au blueprint.

---

## 1. Matrice de Conformité Argolis

Dans les environnements de démonstration et d'avant-vente Google Cloud (Argolis), des règles de gouvernance organisationnelles strictes sont appliquées. Ce blueprint a été conçu pour satisfaire ces règles par défaut :

| Contrainte Organisationnelle | Règle Enforcée dans le Blueprint | Module Responsable |
| :--- | :--- | :--- |
| `constraints/compute.vmExternalIpAccess` | **Aucune adresse IP externe** sur les VMs Bastion, les nœuds GKE ou les connecteurs VPC. L'ensemble des calculs s'effectue dans des sous-réseaux privés. | `networking`, `bastion`, `compute-gke` |
| Sortie Internet Sécurisée & Egress Agentique L7 | Déploiement systématique de **Cloud Router + Cloud NAT** (`nat_log_filter = "ERRORS_ONLY"` par défaut pour FinOps, `"ALL"` en Profil B) complété en option par **Cloud Secure Web Proxy (SWP)** (`enable_secure_web_proxy`, `REGIONAL_MANAGED_PROXY` `10.10.240.0/23`, `NEXT_HOP_ROUTING_MODE`, allowlist L7 priorité 1000 + `deny-all-default-egress` priorité 65000) pour bloquer l'exfiltration par prompt injection. | `networking` |
| Administration & Sécurité Périmétrique | Accès administratif exclusivement via **Cloud IAP (Identity-Aware Proxy)** sur la plage `35.235.240.0/20` (règle firewall ciblée sur le SA du Bastion), **OS Login** obligatoire, et stack **External HTTPS LB + Serverless NEG + WAF + IAP scopé au Backend Service** pour Cloud Run. | `networking`, `bastion`, `security-waf` |
| Private Google Access & DNS Privé VPC-SC | Activé sur tous les sous-réseaux, complété par une zone **Cloud DNS privée `googleapis.com` → `restricted.googleapis.com` (`199.36.153.4/30`)** + route VPC dédiée auto-activée dès que `enable_vpc_sc = true` (`enable_restricted_googleapis_dns`). | `networking` |
| Interconnexion de Services Managés | Réservation d'un bloc CIDR interne `/16` pour **Private Service Access (PSA)** via `servicenetworking.googleapis.com` (auto-activé avec GKE, désactivé par défaut en profil serverless). | `networking` |
| Chiffrement Souverain (CMEK & HSM) | Trousseau **Cloud KMS** régional rotation 90 jours (`7776000s`), niveau `SOFTWARE` ou **`HSM`** (`kms_protection_level`, FIPS 140-2 Level 3), appliqué à GCS, BigQuery, Artifact Registry, Secret Manager, GKE, Cloud Run, Backup for GKE et au disque de démarrage du **Bastion**. | `security-kms`, `data-ai-foundation`, `bastion`, `compute-gke`, `compute-cloudrun` |
| Supply Chain Conteneurs | Dépôt **Artifact Registry** Docker régional avec politiques de nettoyage automatiques, tags immuables en production (`deletion_protection = true`) et `roles/artifactregistry.reader` scopé au dépôt. | `artifact-registry` |
| Gouvernance IA, Agent Engine & Anti-Exfiltration | Garde-fous LLM **Model Armor** (template régional + **Floor Settings projet** imposés par l'infra sur `AI_PLATFORM` et `GOOGLE_MCP_SERVER`), **Secret Manager** régional, bucket GCS staging **Vertex AI Agent Engine / ADK** (CMEK), file **Cloud Tasks** de lissage Provisioned Throughput (PT), frontière `vertex_ai_data_residency` et périmètre **VPC Service Controls** optionnel. | `ai-governance` |
| Lakehouse Vectoriel, RLS & Séparation Ingestion/Inférence | Table BigQuery `rag_embeddings` (`embedding FLOAT64 REPEATED`, `allowed_principals` + **Row-Level Security** `SESSION_USER() IN UNNEST(allowed_principals)`), **SA dédié d'ingestion & DLP (`ai-ingestion-sa`)**, runtimes d'inférence restreignables en lecture seule (`rag_read_only_mode = true`), politique IAM autoritaire (`google_bigquery_dataset_iam_policy`) et **sandbox gVisor MCP** (`06-agent-mcp-sandbox-deployment.yaml`). | `data-ai-foundation`, `compute-gke`, `compute-cloudrun`, `observability` |

---

## 2. Résilience de l'Observabilité & Dérive de Schéma

### Le Problème Historique (`table_invalid_schema`)
Lors de l'exportation des logs GKE vers BigQuery via un sink Cloud Logging, une dérive fréquente survient :
- Les conteneurs système Kubernetes (`kube-system`, `gke-gmp-system`, plugins CNI Fluentbit / Calico / Cilium) produisent des logs non structurés.
- En particulier, le champ `jsonPayload.address` est émis tantôt sous la forme d'une chaîne scalaire (ex: `"10.10.1.5"`), tantôt sous la forme d'un objet JSON complexe (`{"street": "...", "zip": "..."}`).
- Dès que BigQuery reçoit deux types incompatibles pour la même colonne, l'ingestion de la table échoue définitivement avec l'erreur :
  ```text
  Error Code: table_invalid_schema
  Error Detail: This field: address is not a record.
  ```

### La Solution Appliquée dans le Blueprint
Le module `observability` intègre un filtre d'exclusion éprouvé et automatisé :
```text
severity >= DEFAULT
AND NOT (jsonPayload.plugins.ipam.ranges:*)
AND NOT (resource.type="k8s_container" AND (resource.labels.namespace_name="kube-system" OR resource.labels.namespace_name="gke-gmp-system"))
AND NOT (jsonPayload.address:*)
```
De plus, l'option `use_partitioned_tables = true` est activée pour partitionner les tables BigQuery par date d'ingestion, et les **VPC Flow Logs** sont automatiquement exclus du sink BigQuery (`exclude_vpc_flow_logs = !var.enable_gke`) en profil Cloud Run pour éviter tout pic d'ingestion inutile.

### Observabilité GenAI & Model Armor
Lorsque `enable_genai_observability = true` (par défaut), le module `observability` enrichit automatiquement le cockpit Cloud Monitoring avec :
- **4 widgets GenAI Vertex AI** dédiés (appels/latences/erreurs modèles et garde-fous).
- Une **métrique log-based `model_armor_blocks`** (`model_armor_blocks_metric_name`) comptant les prompts et réponses bloqués par Model Armor, couplée à une politique d'alerte SecOps en cas de pic.
- Un **seuil de latence P95 adapté aux LLMs** (`high_latency_threshold_ms = 15000` ms) pour éviter les faux positifs lors du streaming GenAI.

---

## 3. Stratégie d'Identité : Workload Identity & Moindre Privilège

L'utilisation de clés de compte de service JSON téléchargeables (`sa-key.json`) est un risque majeur de sécurité et est proscrite par les audits de conformité.

Ce blueprint applique **Workload Identity** :
1. Un compte de service Google (GSA) dédié est créé par module (`${cluster_name}-ai-sa` ou `${service_name}-sa`).
2. Les rôles IAM stricts sont accordés au GSA :
   - `roles/aiplatform.user` (interrogation des modèles Vertex AI / Gemini)
   - `roles/bigquery.dataEditor` & `roles/bigquery.jobUser` (requêtes et embeddings Lakehouse)
   - `roles/storage.objectUser` (lecture et écriture sur le bucket RAG pour la persistance du snapshot `corpus.json`)
   - `roles/logging.logWriter` & `roles/monitoring.metricWriter`
3. Le compte de service Kubernetes (KSA **`ai-workload-sa`** dans le namespace dédié **`ai-workloads`**, configurables via `gke_kubernetes_namespace` / `gke_kubernetes_service_account`) est relié au GSA via :
   ```hcl
   member = "serviceAccount:${var.project_id}.svc.id.goog[${var.kubernetes_namespace}/${var.kubernetes_service_account}]"
   ```
4. **Séparation Ingestion vs Inférence & Isolation Agents MCP (Lot 4)** :
   - Un compte de service dédié **`ai-ingestion-sa`** (`enable_ingestion_sa = true`, `roles/dlp.user`, `roles/storage.objectUser`, `roles/bigquery.dataEditor`) exécute le pipeline d'ingestion et d'assainissement PII (Cloud DLP) avec accès RLS non filtré (`rag_ingestion_full_access`).
   - Les runtimes d'inférence GKE et Cloud Run peuvent basculer en **lecture seule** (`rag_read_only_mode = true` → `roles/bigquery.dataViewer` & `roles/storage.objectViewer`) et sont filtrés ligne par ligne via **BigQuery RLS** (`allowed_principals`).
   - Sur GKE Autopilot, les serveurs MCP et outils agentiques non fiables s'exécutent dans un bac à sable **gVisor** (`examples/03-sample-app-manifests/06-agent-mcp-sandbox-deployment.yaml` : `runtimeClassName: gvisor`, `readOnlyRootFilesystem`, non-root, drop `ALL`).

### Synchronisation Continue Architecture ⇄ Diagrammes (2D Dendrite & 3D Flygram)
L'architecture live Terraform et ses artefacts visuels (`docs/diagrams/foundation_blueprint_v3.{dendrite,drawio,png}` et `docs/diagrams/foundation_blueprint.flygram.json`) restent alignés de façon déterministe via `make diagrams-sync` et bloquants via `make diagrams-check`, `verify.sh`, GitHub CI et le hook pre-commit (`make install-hooks`).

---

## 4. Stratégie Multi-Workspaces, FinOps & Contrôle Budgétaire

### Deux Workspaces / États Terraform Séparés sur 1 Codebase IaC
Ce blueprint est conçu pour être instancié dans **deux workspaces ou fichiers d'état Terraform distincts** partageant le même code HCL :
- **Workspace Dev / Démo (Profil A Serverless)** : `enable_cloudrun = true`, `enable_gke = false`, `force_destroy = true`.
- **Workspace Production Souveraine (Profil B GKE)** : `enable_gke = true`, `enable_kms = true`, `enable_ai_governance = true`, `enable_backup_dr = true`, `deletion_protection = true`, `force_destroy = false`.

Ne basculez jamais `enable_gke` à chaud sur un même état Terraform live afin d'éviter la destruction/recréation du plan de calcul et des liaisons réseau/IAM.

### Optimisations FinOps Intégrées par Défaut
Pour maintenir les coûts d'infrastructure sous contrôle strict :
1. **Module d'Alerte Budgétaire Cloud Billing (`modules/finops-budget`)** :
   - Surveille le compte de facturation et le projet en continu via `billingbudgets.googleapis.com` (normalisé sur `projects/${data.google_project.project.number}` pour zéro drift).
   - Alertes graduelles par seuils : 50%, 75%, 90% et 100% de la consommation réelle, plus 100% de la consommation prévisionnelle (*forecasted spend*).
2. **Cloud Run Serverless (`cpu_idle = true`)** : En Profil A, `min_instances = 0` et `cpu_idle = true` assurent une facturation strictement à la requête (coût quasi nul au repos).
3. **Log Hygiene & Réseau Adaptatif** : `nat_log_filter = "ERRORS_ONLY"` par défaut (vs `"ALL"` en Profil B), `enable_private_service_access` auto-aligné sur `var.enable_gke` (évite un peering `/16` inutile en démo serverless), et `exclude_vpc_flow_logs` auto-activé lorsque `enable_gke = false`.
4. **Cloud KMS `SOFTWARE` vs `HSM`** : Le mode `SOFTWARE` par défaut évite le surcoût fixe des versions de clés matérielles HSM ; basculez sur `kms_protection_level = "HSM"` (FIPS 140-2 Level 3) uniquement pour les environnements régulés qui l'exigent.
5. **Cluster GKE Autopilot & Cycle de Vie Stockage** : En Profil B, Autopilot facture uniquement les ressources CPU/RAM réservées par les Pods, et les artefacts IA migrent automatiquement vers **Nearline** après 30 jours.

---

## 5. Gestion de l'Authentification & Quota Project (`user_project_override`)

### Quota Project pour l'ADC
Lorsqu'un ingénieur déploie depuis son poste de travail ou un Cloudtop en utilisant l'authentification applicative par défaut (`gcloud auth application-default login`), les jetons OAuth émis n'ont pas de quota project implicitement associé pour les APIs de facturation et de télémétrie.

Sans configuration explicite, les requêtes Terraform déclenchent l'erreur bloquante :
```text
Error 403: Google Cloud Resource Manager API has not been used in project ... before or it is disabled.
```

Le blueprint résout cette contrainte en activant la surcharge du projet de quota dans le provider Google :
```hcl
provider "google" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}
```
Terraform injecte ainsi systématiquement le header HTTP `X-Goog-User-Project: <project_id>` lors de chaque appel d'API.

### Environnements Argolis Multi-Comptes
Dans les organisations Argolis appliquant la contrainte organisationnelle `constraints/iam.allowedPolicyMemberDomains`, l'attribution de rôles IAM à des comptes externes (tels que `@google.com`) est strictement bloquée par l'API Cloud Resource Manager (`FAILED_PRECONDITION: One or more users named in the policy do not belong to a permitted customer`).

Lorsque l'ADC de votre machine est positionné sur un compte externe, il convient de transmettre directement le jeton d'accès du compte Argolis à Terraform :
```bash
export GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token --account=user@votre-domaine.altostrat.com)
terraform apply
```

---

## 6. Convention de Nommage Anti-Collision (`random_string` / FAST pattern)

Les buckets Google Cloud Storage partagent un espace de nommage global unique à l'échelle mondiale. Pour éviter les conflits `409 Bucket name already exists` lors de déploiements concurrents ou répétés :

1. Une ressource `random_string.suffix` est instanciée (4 caractères alphanumériques minuscules).
2. Un préfixe unifié est calculé :
   ```hcl
   locals {
     name_prefix = var.enable_random_suffix ? "${var.resource_prefix}-${random_string.suffix[0].result}" : var.resource_prefix
   }
   ```
3. Ce préfixe est propagé à toutes les ressources (`${local.name_prefix}-vpc`, `${local.name_prefix}-gke`, `${var.project_id}-${local.name_prefix}-rag-docs`), garantissant :
   - L'unicité absolue des noms de buckets.
   - La cohérence visuelle dans la console GCP.
   - La stabilité dans le fichier d'état (`.tfstate`).

---

## 7. Stratégie de Sauvegarde & Disaster Recovery (Backup & DR)

Pour les charges de travail critiques et les démonstrations soumises à de fortes exigences de conformité (secteur bancaire, santé, secteur public), le module `backup-dr` implémente une stratégie de résilience à deux niveaux :

```mermaid
flowchart TD
    subgraph Primary_Region ["Région Primaire (europe-west1)"]
        GKE["GKE Autopilot Workloads\n(Deployments, Pods, Services)"]
        Secrets["Kubernetes Secrets & ConfigMaps"]
        PVC["Persistent Volumes (CSI / Filestore)"]
        
        GKE & Secrets & PVC -->|Backup for GKE\n(Plan quotidien 02h00 UTC)| GKEPlan["GKE Backup Plan\n(Rétention 30j + Delete Lock 7j)"]
        
        Bastion["Bastion Debian 13 (CMEK)"] -->|Backup & DR VM Plan\n& Association Auto| VaultDaily["Vault Opérationnel Local\n- WORM Lock 7 jours"]
    end

    subgraph Secondary_DR_Region ["Région de Repli DR (europe-west4)"]
        VaultDaily -.->|Réplication Cross-Région\nAnti-Ransomware| VaultGeo["Vault Géo-Redondant DR\n- WORM Lock 4 semaines"]
    end
```

### Protection de l'État Applicatif (Backup for GKE & Backup VM Bastion)
Contrairement à un simple snapshot de disque :
- **Backup for GKE** capture la configuration complète du cluster et des namespaces (dont `ai-workloads`), les Persistent Volume Claims (PVC), les Secrets et certificats TLS, avec verrouillage de suppression (`gke_backup_delete_lock_days` et `gke_backup_retention_locked`).
- **Backup & DR VM Plan & Association** (`vm_backup_plan_id`, `bastion_backup_association_id`) rattache automatiquement la VM Bastion chiffrée CMEK au coffre WORM opérationnel dès que `enable_backup_dr = true` et `enable_bastion = true`.

En cas de corruption ou de sinistre de zone/région, l'ensemble de l'application est restaurable en une seule commande (`gcloud beta container backup-restore restores create`) avec un **RTO < 10 minutes**.

---

## 8. Implémentation Applicative de Référence : CivicLens

Ce blueprint fournit le socle neutre et réutilisable. Pour voir comment ces composants sont assemblés pour propulser une application métier complète :

- **[CivicLens (cloud-gtm/civiclens)](https://github.com/cloud-gtm/civiclens)** :
  - **Runtime Applicatif** : API FastAPI sur GKE Autopilot avec autoscaling.
  - **Moteur RAG Hybride** : Cloud SQL PostgreSQL 16 avec extension vectorielle `pgvector` (HNSW) couplé à Vertex AI Gemini.
  - **Souveraineté & Open Data** : Couverture analytique des 35 000 communes françaises (OFGL / DGFiP 2000-2025) et génération de rapports PDF certifiés M57.
  - **Sécurité Périmétrique** : Exposition via External HTTPS Load Balancer, Ingress managé et authentification **Google Cloud Identity-Aware Proxy (IAP)**.


