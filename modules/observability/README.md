# Module Observability (`modules/observability`)

Ce module provisionne une suite d'observabilité de niveau SRE (Site Reliability Engineering) comprenant un exporteur centralisé des logs vers BigQuery, des alertes de détection d'erreurs et un tableau de bord graphique unifié dans Cloud Monitoring.

## 🌟 Fonctionnalités

- **Sink Cloud Logging vers BigQuery Durci contre les Dérives de Schéma & FinOps** :
  - **Problème résolu** : Sur les environnements Kubernetes (GKE), les conteneurs système (`kube-system`, `gke-gmp-system`, plugins CNI) écrivent des objets JSON polymorphes (`jsonPayload.address`). Lorsque ces logs arrivent dans BigQuery, ils provoquent une erreur bloquante **`table_invalid_schema: This field: address is not a record`**, interrompant l'ingestion de tous les logs.
  - **Filtre de résilience appliqué** :
    ```text
    severity >= DEFAULT
    AND NOT (jsonPayload.plugins.ipam.ranges:*)
    AND NOT (resource.type="k8s_container" AND (resource.labels.namespace_name="kube-system" OR resource.labels.namespace_name="gke-gmp-system"))
    AND NOT (jsonPayload.address:*)
    ```
  - **Contrôle FinOps VPC Flow Logs** : Lorsque `exclude_vpc_flow_logs = true` (activé automatiquement au niveau racine hors GKE), ajoute `AND NOT (logName:"compute.googleapis.com%2Fvpc_flows")` au filtre effectif (`effective_log_filter`) afin d'éviter les pics d'ingestion BigQuery en démo serverless.
- **Dataset BigQuery Partitionné, Chiffré CMEK & IAM Autoritaire** :
  - Ingestion dans des tables partitionnées par jour (`use_partitioned_tables = true`), rétention 90 jours (`7776000000 ms`), chiffrement CMEK optionnel (`enable_cmek` / `kms_key_name`).
  - Politique IAM autoritaire (`restrict_default_access = true` par défaut) retirant `projectReaders`/`projectWriters` et n'autorisant en écriture que le `writer_identity` du sink.
- **Politiques d'Alerte Automatisées (SRE + GenAI SecOps)** :
  - Taux d'erreurs HTTP 5xx > 5 % sur 5 min (External HTTPS LB + optionnellement Cloud Run via `enable_cloudrun_alerts = true`).
  - Latence backend P95 > `high_latency_threshold_ms` (`15000 ms` par défaut, adapté au streaming/inférence GenAI LLM).
  - **Métrique log-based & Alerte Model Armor** (`enable_genai_observability = true`) : `google_logging_metric.model_armor_blocks` compte les prompts/réponses bloqués (`MATCH_FOUND`), et `google_monitoring_alert_policy.model_armor_blocks` déclenche une alerte SecOps au-delà de `model_armor_alert_threshold` (`5` blocages sur 5 min par défaut).
- **Cockpit Unifié Cloud Monitoring (7 widgets Infra + 4 widgets GenAI)** :
  - **7 widgets Infra/SRE** : CPU et mémoire Pods GKE, requêtes Ingress/WAF par classe HTTP, latences P95 Ingress, stockage GCS RAG, invocations Cloud Run et CPU P95 Cloud Run.
  - **4 widgets GenAI Vertex AI & Model Armor** (si `enable_genai_observability = true`) : Invocations modèles Vertex AI (`req/s` & HTTP 429), consommation de tokens (Input / Output), latences P95 Vertex AI serving (ms) et événements bloqués Model Armor (`MATCH_FOUND` / 5 min).

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP pour le dataset BigQuery de logs | `string` | `"europe-west1"` | Non |
| `enable_log_sink` | Activer l'export Cloud Logging vers BigQuery | `bool` | `true` | Non |
| `sink_name` | Nom du sink Cloud Logging | `string` | `"ai-foundation-log-sink"` | Non |
| `create_log_dataset` | Créer un nouveau dataset BigQuery pour les logs | `bool` | `true` | Non |
| `log_dataset_name` | Nom du dataset BigQuery de logs | `string` | `"ai_foundation_logs"` | Non |
| `existing_bigquery_dataset_id` | ID de dataset existant (si `create_log_dataset = false`) | `string` | `""` | Non |
| `log_filter` | Requête de filtre d'exclusion des logs | `string` | *(voir ci-dessus)* | Non |
| `alert_email_address` | Email pour la réception des alertes SRE & Model Armor | `string` | `""` | Non |
| `enable_dashboard` | Provisionner le tableau de bord Cloud Monitoring | `bool` | `true` | Non |
| `dashboard_display_name` | Titre du tableau de bord Cloud Monitoring | `string` | `"🤖 AI Foundation - Cockpit Observabilité & FinOps"` | Non |
| `force_destroy` | Supprimer le contenu du dataset logs lors d'un `terraform destroy` | `bool` | `false` | Non |
| `kms_key_name` | Clé Cloud KMS CryptoKey (CMEK) pour le dataset BigQuery de logs | `string` | `""` | Non |
| `enable_cmek` | Activer explicitement le bloc CMEK (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `enable_cloudrun_alerts` | Activer l'alerte HTTP 5xx dédiée Cloud Run | `bool` | `false` | Non |
| `restrict_default_access` | Remplacer autoritairement les ACLs par défaut du dataset logs (`google_bigquery_dataset_iam_policy`) | `bool` | `true` | Non |
| `dataset_owner_members` | Membres IAM additionnels `roles/bigquery.dataOwner` sur le dataset logs | `list(string)` | `[]` | Non |
| `dataset_viewer_members` | Membres IAM `roles/bigquery.dataViewer` sur le dataset logs | `list(string)` | `[]` | Non |
| `high_latency_threshold_ms` | Seuil de latence backend P95 en ms déclenchant l'alerte (> 0 ; adapté GenAI) | `number` | `15000` | Non |
| `enable_genai_observability` | Activer les 4 widgets GenAI/Model Armor, la métrique `model_armor_blocks` et l'alerte pic Model Armor | `bool` | `true` | Non |
| `exclude_vpc_flow_logs` | Exclure `compute.googleapis.com/vpc_flows` du sink BigQuery (FinOps) | `bool` | `false` | Non |
| `model_armor_alert_threshold` | Nombre de prompts/réponses bloqués sur 5 min déclenchant l'alerte SecOps (> 0) | `number` | `5` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `log_sink_name` | Nom de la ressource Sink Cloud Logging |
| `log_sink_writer_identity` | Identité de service (SA) du sink d'exportation |
| `log_dataset_id` | Identifiant du dataset BigQuery contenant les tables de logs |
| `dashboard_id` | Identifiant du tableau de bord Cloud Monitoring |
| `high_latency_threshold_ms` | Seuil configuré de latence P95 en ms (ou `null` si `alert_email_address` est vide) |
| `model_armor_blocks_metric_name` | Nom de la métrique Cloud Logging comptant les blocages Model Armor (`MATCH_FOUND`) |
| `effective_log_filter` | Filtre effectif appliqué au sink Cloud Logging (incluant l'exclusion éventuelle des VPC Flow Logs) |

## 💡 Exemple d'Utilisation

```hcl
module "observability" {
  source = "./modules/observability"

  project_id                  = "mon-projet-gcp"
  region                      = "europe-west1"
  alert_email_address         = "equipe-sre@example.com"
  enable_dashboard            = true
  enable_genai_observability  = true
  high_latency_threshold_ms   = 15000
  model_armor_alert_threshold = 5
  exclude_vpc_flow_logs       = false
}
```
