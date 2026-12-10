# Module Data & AI Foundation (`modules/data-ai-foundation`)

Ce module provisionne les briques de données managées et de stockage d'Intelligence Artificielle nécessaires à l'alimentation des LLMs, pipelines RAG (Retrieval-Augmented Generation) et architectures Lakehouse sur Google Cloud.

## 🌟 Fonctionnalités

- **Activation Automatisée des APIs Fondatrices** :
  - `aiplatform.googleapis.com` (Vertex AI, Gemini, Model Garden).
  - `bigquery.googleapis.com` (Moteur d'analytique et indexation vectorielle).
- **BigQuery Lakehouse & Table Vectorielle RAG (`rag_embeddings`)** :
  - Dataset régionalisé (`location = var.region`) avec chiffrement **CMEK** optionnel (`enable_cmek` / `kms_key_name`) et politique IAM autoritaire (`restrict_default_access`) retirant `projectReaders`/`projectWriters` par défaut.
  - Table vectorielle `google_bigquery_table.rag_embeddings` activée par défaut (`enable_vector_table = true`, `vector_table_id = "rag_embeddings"`), prête pour `VECTOR_SEARCH` avec Vertex AI (`gemini-embedding-2`) :
    - Partitionnement quotidien (`time_partitioning.type = "DAY"`) sur `created_at` (`TIMESTAMP REQUIRED`).
    - Clustering sur `["doc_id"]`.
    - Schéma structuré : `doc_id`, `chunk_id`, `title`, `source_uri`, `content`, `embedding` (`FLOAT64 REPEATED`), `created_at`.
    - Chiffrement CMEK hérité (`encryption_configuration`) et `deletion_protection = !var.delete_contents_on_destroy`.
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
