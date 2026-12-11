# Module Data & AI Foundation (`modules/data-ai-foundation`)

Ce module provisionne les briques de données managées et de stockage d'Intelligence Artificielle nécessaires à l'alimentation des LLMs, pipelines RAG (Retrieval-Augmented Generation) et architectures Lakehouse sur Google Cloud.

## 🌟 Fonctionnalités

- **Activation Automatisée des APIs Fondatrices** :
  - `aiplatform.googleapis.com` (Vertex AI, Gemini, Model Garden).
  - `bigquery.googleapis.com` (Moteur d'analytique et indexation vectorielle).
  - `dlp.googleapis.com` (Cloud Data Loss Prevention / Sensitive Data Protection pour l'assainissement PII en pipeline d'ingestion lorsque `enable_ingestion_sa = true`).
- **BigQuery Lakehouse, Table Vectorielle RAG (`rag_embeddings`) & Row-Level Security (RLS)** :
  - Dataset régionalisé (`location = var.region`) avec chiffrement **CMEK** optionnel (`enable_cmek` / `kms_key_name`) et politique IAM autoritaire (`restrict_default_access`) retirant `projectReaders`/`projectWriters` par défaut.
  - Table vectorielle `google_bigquery_table.rag_embeddings` activée par défaut (`enable_vector_table = true`, `vector_table_id = "rag_embeddings"`), prête pour `VECTOR_SEARCH` avec Vertex AI (`gemini-embedding-2`) :
    - Partitionnement quotidien (`time_partitioning.type = "DAY"`) sur `created_at` (`TIMESTAMP REQUIRED`).
    - Clustering sur `["doc_id"]`.
    - Schéma structuré : `doc_id`, `chunk_id`, `title`, `source_uri`, `content`, `embedding` (`FLOAT64 REPEATED`), `allowed_principals` (`STRING REPEATED`), `created_at`.
    - Chiffrement CMEK hérité (`encryption_configuration`) et `deletion_protection = !var.delete_contents_on_destroy`.
  - **Row-Level Security (`enable_vector_rls = true`)** : déploie `google_bigquery_row_access_policy.rag_embeddings_ingestion_admin` (`filter_predicate = "TRUE"` pour le SA d'ingestion + `vector_rls_admin_grantees`) et `google_bigquery_row_access_policy.rag_embeddings_principal_filter` (`SESSION_USER() IN UNNEST(allowed_principals) OR '*' IN UNNEST(allowed_principals)` pour `vector_rls_reader_grantees`) afin d'empêcher toute fuite de contexte inter-utilisateurs.
- **Compte de Service Dédié à l'Ingestion & DLP (`enable_ingestion_sa = true`)** :
  - Sépare strictement le pipeline d'écriture/indexation (`google_service_account.ingestion_sa`, doté de `roles/storage.objectUser` sur le bucket RAG, `roles/bigquery.dataEditor` sur le dataset, `roles/bigquery.jobUser`, `roles/aiplatform.user`, `roles/dlp.user` et `roles/logging.logWriter`) des runtimes d'inférence qui peuvent basculer en lecture seule (`rag_read_only_mode = true`).
  - Liaison Workload Identity GKE optionnelle (`enable_gke_ingestion_workload_identity`) sur `gke_kubernetes_namespace/gke_ingestion_service_account` (`ai-workloads/ai-ingestion-sa`).
- **Double Bucket Cloud Storage Sécurisé** :
  - **Bucket Documents RAG** (`gs://...-rag-docs`) : Stockage des PDFs, textes et bases documentaires avec versioning activé, purge des versions archivées (`num_newer_versions = 3`), chiffrement CMEK et CORS optionnel (`cors_allowed_origins = []` par défaut).
  - **Bucket Modèles & Artefacts** (`gs://...-ai-artifacts`) : Stockage des adaptateurs LoRA, traces d'évaluation et caches avec cycle de vie FinOps (`NEARLINE` à 30j → `COLDLINE` à 60j → `Delete` à 180j, plus purge des versions archivées `num_newer_versions = 3`).
- **Sécurité du Stockage** :
  - `uniform_bucket_level_access = true` et `public_access_prevention = "enforced"` imposés sur tous les buckets.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP pour le dataset BigQuery et les buckets GCS | `string` | `"europe-west1"` | Non |
| `dataset_id` | Identifiant du dataset BigQuery | `string` | `"ai_lakehouse"` | Non |
| `dataset_friendly_name` | Nom d'affichage du dataset | `string` | `"AI Lakehouse & Vector Store"` | Non |
| `dataset_description` | Description du dataset | `string` | `"Managed BigQuery dataset for AI grounding, vector search, embeddings, and analytics"` | Non |
| `default_table_expiration_ms` | Expiration par défaut des tables en millisecondes | `number` | `null` | Non |
| `delete_contents_on_destroy` | Supprimer les tables du dataset lors d'un `terraform destroy` (pilote aussi `deletion_protection` sur la table vectorielle) | `bool` | `false` | Non |
| `rag_bucket_name` | Nom personnalisé pour le bucket RAG (auto-généré si vide) | `string` | `""` | Non |
| `artifacts_bucket_name` | Nom personnalisé pour le bucket Artefacts (auto-généré si vide) | `string` | `""` | Non |
| `random_suffix` | Suffixe aléatoire optionnel ajouté aux noms par défaut des buckets | `string` | `""` | Non |
| `cors_allowed_origins` | Origines autorisées pour les requêtes CORS (liste vide par défaut pour la sécurité) | `list(string)` | `[]` | Non |
| `labels` | Labels de ressources à propager | `map(string)` | `{tier = "ai-foundation"}` | Non |
| `force_destroy` | Autoriser la suppression des buckets GCS non vides (utile en teardown démo) | `bool` | `false` | Non |
| `kms_key_name` | Clé Cloud KMS CryptoKey (CMEK) pour BigQuery (dataset + table vectorielle) et buckets GCS | `string` | `""` | Non |
| `enable_cmek` | Activer explicitement les blocs CMEK (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `restrict_default_access` | Remplacer autoritairement les ACLs BigQuery par défaut (`google_bigquery_dataset_iam_policy`, supprime `projectReaders`/`projectWriters`) | `bool` | `false` | Non |
| `dataset_owner_members` | Membres IAM additionnels avec `roles/bigquery.dataOwner` (aux côtés de `projectOwners`) | `list(string)` | `[]` | Non |
| `dataset_editor_members` | Membres IAM avec `roles/bigquery.dataEditor` quand `restrict_default_access = true` | `list(string)` | `[]` | Non |
| `dataset_viewer_members` | Membres IAM avec `roles/bigquery.dataViewer` quand `restrict_default_access = true` | `list(string)` | `[]` | Non |
| `enable_vector_table` | Provisionner la table BigQuery vectorielle partitionnée/clusterisée compatible `VECTOR_SEARCH` | `bool` | `true` | Non |
| `vector_table_id` | Identifiant de la table vectorielle RAG dans le dataset Lakehouse | `string` | `"rag_embeddings"` | Non |
| `enable_ingestion_sa` | Provisionner le Service Account dédié d'ingestion RAG & DLP séparé du runtime d'inférence | `bool` | `true` | Non |
| `enable_ingestion_dataset_iam` | Activer explicitement le binding IAM dataset BigQuery pour le SA d'ingestion (`null` = auto hors `restrict_default_access`) | `bool` | `null` | Non |
| `enable_gke_ingestion_workload_identity` | Lier le SA d'ingestion à un KSA GKE via Workload Identity dans ce module | `bool` | `false` | Non |
| `gke_kubernetes_namespace` | Namespace Kubernetes pour le binding Workload Identity d'ingestion | `string` | `"ai-workloads"` | Non |
| `gke_ingestion_service_account` | Nom du KSA Kubernetes lié au SA d'ingestion RAG | `string` | `"ai-ingestion-sa"` | Non |
| `enable_vector_rls` | Activer les politiques BigQuery Row-Level Security (RLS) basées sur `allowed_principals` | `bool` | `true` | Non |
| `enable_vector_rls_reader_policy` | Provisionner la politique RLS filtrée lecteur pour `vector_rls_reader_grantees` dans ce module | `bool` | `false` | Non |
| `vector_rls_reader_grantees` | Bénéficiaires IAM soumis au filtrage RLS `allowed_principals` | `list(string)` | `[]` | Non |
| `vector_rls_admin_grantees` | Bénéficiaires IAM additionnels ayant un accès non filtré aux lignes `rag_embeddings` avec le SA d'ingestion | `list(string)` | `[]` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `dataset_id` | Identifiant du dataset BigQuery |
| `dataset_name` | Nom convivial du dataset BigQuery |
| `rag_bucket_name` | Nom du bucket Cloud Storage pour les documents RAG |
| `rag_bucket_url` | URL au format `gs://...` pour les documents RAG |
| `artifacts_bucket_name` | Nom du bucket Cloud Storage pour les modèles et artefacts |
| `artifacts_bucket_url` | URL au format `gs://...` pour les modèles et artefacts |
| `vector_table_id` | Identifiant de la table vectorielle BigQuery (`rag_embeddings`, ou `null` si désactivée) |
| `vector_table_fqn` | Identifiant complet `<project>.<dataset>.<table>` prêt pour `VECTOR_SEARCH` |
| `vector_table_schema` | Schéma JSON de la table vectorielle BigQuery `rag_embeddings` (incluant `allowed_principals`) |
| `ingestion_service_account_email` | Email du Service Account dédié d'ingestion RAG & DLP (si `enable_ingestion_sa = true`) |
| `ingestion_service_account_name` | Nom complet du Service Account dédié d'ingestion RAG & DLP (si `enable_ingestion_sa = true`) |
| `vector_rls_admin_policy_id` | ID de la politique BigQuery Row-Level Access non filtrée pour l'ingestion (si activée) |
| `vector_rls_reader_policy_id` | ID de la politique BigQuery Row-Level Access filtrée par `allowed_principals` (si activée) |

## 💡 Exemple d'Utilisation

```hcl
module "data_ai" {
  source = "./modules/data-ai-foundation"

  project_id          = "mon-projet-gcp"
  region              = "europe-west1"
  dataset_id          = "mon_lakehouse_rag"
  enable_vector_table = true
  vector_table_id     = "rag_embeddings"
  enable_cmek         = true
  kms_key_name        = module.kms[0].crypto_key_id
}
```
