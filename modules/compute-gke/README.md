# Module Compute GKE (`modules/compute-gke`)

Ce module déploie un cluster **Google Kubernetes Engine (GKE) Autopilot** privé, conforme aux standards de gouvernance Argolis et conçu pour exécuter des charges de travail d'Intelligence Artificielle générative, des pipelines RAG et des agents autonomes.

## 🌟 Fonctionnalités

- **Mode Autopilot Managé** : Dimensionnement automatique, patching et gestion sans tracas des nœuds de calcul.
- **Cluster 100% Privé (Argolis Ready)** :
  - `enable_private_nodes = true` : Aucun nœud Kubernetes ne possède d'adresse IP externe.
  - Toutes les communications sortantes vers Internet (téléchargement d'images de conteneurs, modèles ou packages) transitent par le Cloud NAT.
- **Master Authorized Networks** :
  - Restreint l'accès au plan de contrôle Kubernetes aux seules plages CIDR internes autorisées (VPC et Bastion).
- **Workload Identity Google Cloud** :
  - Établit une liaison cryptographique sécurisée entre le compte de service Kubernetes (`kubernetes_namespace = "ai-workloads"` / `kubernetes_service_account = "ai-workload-sa"` par défaut) et le compte de service Google (GSA).
  - Élimine le besoin de clés JSON statiques téléchargées.
- **Chiffrement Applicatif CMEK & Backup for GKE** :
  - Supporte `database_encryption` (`ENCRYPTED` via `enable_cmek` / `kms_key_name`) pour chiffrer les Secrets Kubernetes au niveau applicatif.
  - Synchronise l'addon `gke_backup_agent_config` via `enable_gke_backup` (le plan `google_gke_backup_backup_plan` est géré de manière centralisée dans `modules/backup-dr`).
- **Rôles IAM Moindre Privilège (Scopés à la Ressource & Mode Lecture Seule RAG)** :
  - `roles/aiplatform.user` : Inférence via Vertex AI (Gemini 4 / 3.8 Flash, `gemini-embedding-2`, Model Garden).
  - `roles/bigquery.dataEditor` (ou `roles/bigquery.dataViewer` si `rag_read_only_mode = true`) strictement scopé au `dataset_id` via `google_bigquery_dataset_iam_member`, et `roles/bigquery.jobUser`.
  - `roles/storage.objectUser` (ou `roles/storage.objectViewer` sur `rag_bucket_name` si `rag_read_only_mode = true`, pour séparer l'inférence en lecture seule du pipeline d'ingestion dédié `ai-ingestion-sa`) strictement scopé aux buckets cibles via `google_storage_bucket_iam_member`, jamais au niveau projet.
  - `roles/logging.logWriter` et `roles/monitoring.metricWriter` : Observabilité native.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP pour le cluster GKE | `string` | `"europe-west1"` | Non |
| `cluster_name` | Nom du cluster GKE Autopilot | `string` | `"ai-foundation-gke"` | Non |
| `network_id` | ID ou self_link du réseau VPC | `string` | - | **Oui** |
| `subnet_id` | ID ou self_link du sous-réseau primaire | `string` | - | **Oui** |
| `pods_secondary_range_name` | Nom de la plage secondaire pour les Pods | `string` | `"gke-pods"` | Non |
| `services_secondary_range_name` | Nom de la plage secondaire pour les Services | `string` | `"gke-services"` | Non |
| `master_ipv4_cidr_block` | Bloc CIDR `/28` dédié au plan de contrôle privé | `string` | `"172.16.254.0/28"` | Non |
| `enable_private_endpoint` | Utiliser uniquement l'endpoint privé pour le master (désactive l'endpoint public) | `bool` | `false` | Non |
| `master_authorized_cidr_blocks` | Liste des blocs CIDR autorisés pour `kubectl` | `list(object)` | `[{cidr_block = "10.0.0.0/8", display_name = "internal-vpc-and-bastion"}]` | Non |
| `kubernetes_namespace` | Namespace Kubernetes pour la liaison Workload Identity | `string` | `"ai-workloads"` | Non |
| `kubernetes_service_account` | Nom du Service Account Kubernetes (KSA) | `string` | `"ai-workload-sa"` | Non |
| `deletion_protection` | Protection contre la suppression accidentelle | `bool` | `false` | Non |
| `enable_gke_backup` | Activer l'addon `gke_backup_agent_config` (synchronisé avec `modules/backup-dr`) | `bool` | `false` | Non |
| `rag_bucket_name` | Nom du bucket GCS RAG pour IAM scopé (`roles/storage.objectUser`) | `string` | `""` | Non |
| `artifacts_bucket_name` | Nom du bucket GCS artefacts pour IAM scopé (`roles/storage.objectUser`) | `string` | `""` | Non |
| `dataset_id` | ID du dataset BigQuery Lakehouse pour IAM scopé (`roles/bigquery.dataEditor`) | `string` | `""` | Non |
| `enable_dataset_iam` | Activer explicitement le binding IAM dataset BigQuery (`null` = auto) | `bool` | `null` | Non |
| `enable_rag_bucket_iam` | Activer explicitement le binding IAM bucket RAG (`null` = auto) | `bool` | `null` | Non |
| `enable_artifacts_bucket_iam` | Activer explicitement le binding IAM bucket artefacts (`null` = auto) | `bool` | `null` | Non |
| `kms_key_name` | Clé Cloud KMS (CMEK) optionnelle pour `database_encryption` | `string` | `""` | Non |
| `enable_cmek` | Active explicitement `database_encryption` (CMEK, `null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `rag_read_only_mode` | Restreindre le SA d'inférence/agent GKE en lecture seule sur les magasins RAG (`roles/bigquery.dataViewer` + `roles/storage.objectViewer`) | `bool` | `false` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `cluster_id` | Identifiant du cluster GKE |
| `cluster_name` | Nom du cluster GKE |
| `cluster_endpoint` | Adresse IP du point de terminaison du plan de contrôle |
| `cluster_ca_certificate` | Certificat CA du cluster (sensible) |
| `workload_service_account_email` | Email du Google Service Account Workload Identity |
| `workload_service_account_name` | Nom du Google Service Account Workload Identity |
| `private_endpoint_enabled` | Indique si l'endpoint privé du plan de contrôle est actif |
| `database_encryption_key_name` | Clé Cloud KMS configurée pour le chiffrement applicatif des Secrets (ou `null`) |
| `rag_bucket_iam_role` | Rôle IAM effectif sur le bucket RAG (`roles/storage.objectViewer` si `rag_read_only_mode = true`) |
| `dataset_iam_role` | Rôle IAM effectif attribué par ce module sur le dataset BigQuery (`null` si géré par politique autoritaire) |

## 💡 Exemple d'Utilisation

```hcl
module "gke" {
  source = "./modules/compute-gke"

  project_id                    = "mon-projet-gcp"
  region                        = "europe-west1"
  cluster_name                  = "mon-cluster-ia"
  network_id                    = module.networking.network_id
  subnet_id                     = module.networking.subnet_id
  pods_secondary_range_name     = module.networking.pods_secondary_range_name
  services_secondary_range_name = module.networking.services_secondary_range_name
}
```
