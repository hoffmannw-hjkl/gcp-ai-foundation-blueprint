# Module Compute Cloud Run (`modules/compute-cloudrun`)

Ce module fournit une infrastructure d'exécution **Serverless** basée sur **Cloud Run v2**, idéale pour déployer rapidement des prototypes d'IA, des microservices d'inférence, des APIs FastAPI/Flask ou des tableaux de bord Streamlit sans la complexité opérationnelle d'un orchestrateur complet.

## 🌟 Fonctionnalités

- **Direct VPC Egress (par défaut, sans surcoût fixe)** :
  - `enable_direct_vpc_egress = true` raccorde nativement le conteneur Cloud Run v2 au réseau et sous-réseau VPC (`vpc_network_name` / `subnet_name`) sans déployer de VMs `e2-micro` de connecteur VPC 24/7.
  - Fallback optionnel vers un Serverless VPC Access Connector legacy (`enable_vpc_connector = true`, `/28`) si requis.
- **Scale-to-Zero & Facturation FinOps à la Requête** :
  - `min_instance_count = 0` et `cpu_idle = true` par défaut (avec `startup_cpu_boost = true`) : coût quasi nul au repos tout en maintenant le streaming SSE/LLM actif sur `request_timeout = "300s"`.
- **Intégration Native WAF / External HTTPS LB (`modules/security-waf`)** :
  - Exporte `service_name` pour le rattachement direct au Serverless NEG (`cloudrun_neg`) de `modules/security-waf`. Lorsque `enable_waf = true` au niveau racine, `ingress_settings` bascule automatiquement sur `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER` pour empêcher tout contournement du WAF et d'IAP.
- **Compte de Service Dédié & IAM Scopé à la Ressource (Mode Lecture Seule RAG)** :
  - Liaison `roles/aiplatform.user`, `roles/bigquery.jobUser` et `roles/logging.logWriter` au projet, et droits données strictement scopés aux ressources cibles : `google_bigquery_dataset_iam_member` (`dataset_id`) et `google_storage_bucket_iam_member` (`rag_bucket_name`, `artifacts_bucket_name`).
  - Lorsque `rag_read_only_mode = true`, le compte de service d'inférence Cloud Run est restreint à `roles/bigquery.dataViewer` et `roles/storage.objectViewer` sur les magasins RAG (séparation stricte avec le compte d'ingestion dédié).
- **Chiffrement CMEK & Protection** :
  - Chiffrement de l'image conteneur de révision via `enable_cmek` / `kms_key_name` (`template.encryption_key`) et protection `deletion_protection`.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP pour le service et le réseau | `string` | `"europe-west1"` | Non |
| `service_name` | Nom du service Cloud Run v2 | `string` | `"ai-service"` | Non |
| `container_image` | Image de conteneur à déployer | `string` | `"us-docker.pkg.dev/cloudrun/container/hello"` | Non |
| `container_port` | Port d'écoute du conteneur | `number` | `8080` | Non |
| `cpu` | Nombre de vCPUs par instance (ex: `1`, `2`, `4`) | `string` | `"2"` | Non |
| `memory` | Mémoire par instance (ex: `1Gi`, `2Gi`, `4Gi`) | `string` | `"2Gi"` | Non |
| `min_instance_count` | Nombre minimum d'instances (`0` pour scale-to-zero) | `number` | `0` | Non |
| `max_instance_count` | Nombre maximum d'instances pour l'auto-scaling | `number` | `10` | Non |
| `ingress_settings` | Paramètre d'ingress (`INGRESS_TRAFFIC_ALL`, `INGRESS_TRAFFIC_INTERNAL_ONLY`, `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER`) | `string` | `"INGRESS_TRAFFIC_ALL"` | Non |
| `request_timeout` | Durée maximale par requête (ex: `300s` pour SSE/LLM streaming) | `string` | `"300s"` | Non |
| `cpu_idle` | Facturation CPU à la requête (`true` par défaut, FinOps ; `startup_cpu_boost` actif) | `bool` | `true` | Non |
| `allow_unauthenticated` | Autoriser les invocations publiques sans token IAM (laisser `false` en production/Argolis) | `bool` | `false` | Non |
| `env_vars` | Variables d'environnement pour le conteneur | `map(string)` | `{}` | Non |
| `enable_direct_vpc_egress` | Activer Direct VPC Egress Cloud Run v2 (recommandé) | `bool` | `true` | Non |
| `enable_vpc_connector` | Activer le connecteur Serverless VPC Access legacy (fallback) | `bool` | `false` | Non |
| `vpc_network_name` | Nom du réseau VPC auquel raccorder le service | `string` | `""` | Non |
| `subnet_name` | Nom du sous-réseau pour Direct VPC Egress | `string` | `""` | Non |
| `vpc_egress` | Mode VPC Egress (`ALL_TRAFFIC` ou `PRIVATE_RANGES_ONLY`) | `string` | `"ALL_TRAFFIC"` | Non |
| `vpc_connector_cidr` | Plage `/28` dédiée au connecteur VPC legacy | `string` | `"10.8.0.0/28"` | Non |
| `vpc_connector_id` | ID d'un connecteur VPC existant (si déjà provisionné) | `string` | `""` | Non |
| `rag_bucket_name` | Nom du bucket GCS RAG pour IAM scopé (`roles/storage.objectUser`) | `string` | `""` | Non |
| `artifacts_bucket_name` | Nom du bucket GCS artefacts pour IAM scopé (`roles/storage.objectUser`) | `string` | `""` | Non |
| `dataset_id` | ID du dataset BigQuery Lakehouse pour IAM scopé (`roles/bigquery.dataEditor`) | `string` | `""` | Non |
| `enable_dataset_iam` | Activer explicitement le binding IAM dataset BigQuery (`null` = auto) | `bool` | `null` | Non |
| `enable_rag_bucket_iam` | Activer explicitement le binding IAM bucket RAG (`null` = auto) | `bool` | `null` | Non |
| `enable_artifacts_bucket_iam` | Activer explicitement le binding IAM bucket artefacts (`null` = auto) | `bool` | `null` | Non |
| `deletion_protection` | Activer la protection contre la suppression du service Cloud Run | `bool` | `false` | Non |
| `kms_key_name` | Clé Cloud KMS CryptoKey (CMEK) pour chiffrer les révisions conteneur | `string` | `""` | Non |
| `enable_cmek` | Activer explicitement le chiffrement CMEK (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `rag_read_only_mode` | Restreindre le SA d'inférence/agent Cloud Run en lecture seule sur les magasins RAG (`roles/bigquery.dataViewer` + `roles/storage.objectViewer`) | `bool` | `false` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `service_id` | Identifiant du service Cloud Run |
| `service_name` | Nom du service Cloud Run (consommé par le Serverless NEG de `modules/security-waf`) |
| `service_uri` | URL HTTPS du point de terminaison du service |
| `service_account_email` | Email du compte de service dédié |
| `vpc_connector_id` | Identifiant du connecteur Serverless VPC Access (ou `null` en Direct VPC Egress) |
| `encryption_key` | Clé Cloud KMS configurée sur la révision Cloud Run (ou `null` si Google-managed) |
| `cpu_idle` | État effectif du throttling CPU hors requête (`true` par défaut) |
| `rag_bucket_iam_role` | Rôle IAM effectif sur le bucket RAG (`roles/storage.objectViewer` si `rag_read_only_mode = true`) |
| `dataset_iam_role` | Rôle IAM effectif attribué par ce module sur le dataset BigQuery (`null` si géré par politique autoritaire) |

## 💡 Exemple d'Utilisation

```hcl
module "fast_api" {
  source = "./modules/compute-cloudrun"

  project_id            = "mon-projet-gcp"
  region                = "europe-west1"
  service_name          = "rag-fastapi"
  vpc_network_name      = module.networking.network_name
  subnet_name           = module.networking.subnet_name
  ingress_settings      = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
  container_image       = "europe-west1-docker.pkg.dev/mon-projet-gcp/apps/rag-api:v1"
  cpu_idle              = true
  allow_unauthenticated = false
}
```
