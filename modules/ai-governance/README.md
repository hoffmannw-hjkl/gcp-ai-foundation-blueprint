# Module AI Governance (`modules/ai-governance`)

Ce module fournit la couche de **gouvernance IA souveraine et d'industrialisation agentique** pour les déploiements d'entreprise Google Cloud : garde-fous LLM (**Model Armor**), gestion régionale de secrets (**Secret Manager**), bucket de staging **Vertex AI Agent Engine / ADK**, file **Cloud Tasks** de lissage Provisioned Throughput (PT), activation **Discovery Engine** et périmètre anti-exfiltration **VPC Service Controls** optionnel.

## 🌟 Fonctionnalités

- **APIs Gouvernance, Search & Lissage** : Active `modelarmor.googleapis.com`, `secretmanager.googleapis.com`, `discoveryengine.googleapis.com`, ainsi que `cloudtasks.googleapis.com` (si `enable_pt_smoothing_queue = true`) et `accesscontextmanager.googleapis.com` (si `enable_vpc_sc = true` avec `access_policy_id` non vide).
- **Model Armor (`google_model_armor_template.guardrail` & `google_model_armor_floorsetting.project_floor`)** :
  - Protection anti-injection de prompt et jailbreak (`pi_and_jailbreak_filter_settings`).
  - Filtrage des URIs malveillantes (`malicious_uri_filter_settings`).
  - Détection de données sensibles (SDP / DLP `basic_config`).
  - Filtres Responsible AI (`DANGEROUS`, `HATE_SPEECH`, `HARASSMENT`, `SEXUALLY_EXPLICIT`).
  - **Floor Settings imposés par l'infrastructure (`enable_model_armor_floor_setting = true`)** : déploie `google_model_armor_floorsetting.project_floor` (`location = "global"`) en mode `INSPECT_AND_BLOCK` sur `model_armor_floor_integrated_services` (`["AI_PLATFORM", "GOOGLE_MCP_SERVER"]` par défaut) pour garantir la sanction inline des prompts et outils MCP quel que soit le code applicatif.
  - Journalisation complète (`log_template_operations = true`, `log_sanitize_operations = true`) et attribution `roles/modelarmor.user` aux comptes de service applicatifs (`model_armor_user_members`).
- **Secret Manager Régional (`google_secret_manager_secret.ai_app_config`)** :
  - Réplication `user_managed` ancrée dans `var.region` avec chiffrement CMEK optionnel (`enable_cmek` / `kms_key_name`), `deletion_protection` et IAM scopé (`roles/secretmanager.secretAccessor`).
- **Bucket Staging Vertex AI Agent Engine / ADK (`google_storage_bucket.agent_engine_staging`)** :
  - Activé par défaut (`enable_agent_engine_staging = true`) : bucket régional `STANDARD`, `uniform_bucket_level_access = true`, `public_access_prevention = "enforced"`, versioning activé, purge des versions archivées à 30 jours, chiffrement CMEK optionnel et IAM scopé (`roles/storage.objectUser` pour `model_armor_user_members`).
- **File Cloud Tasks de Lissage Provisioned Throughput (`google_cloud_tasks_queue.vertex_pt_smoothing`)** :
  - Activée par défaut (`enable_pt_smoothing_queue = true`) pour lisser les pics de trafic agentique vers les quotas Vertex AI PT (`pt_max_dispatches_per_second = 50`, `pt_max_concurrent_dispatches = 20`, 5 tentatives backoff 1s–30s, logging 100 %), avec attribution `roles/cloudtasks.enqueuer` aux `model_armor_user_members`.
- **VPC Service Controls Optionnel (`google_access_context_manager_service_perimeter.ai_perimeter`)** :
  - Activé si `enable_vpc_sc = true` (validation stricte exigeant `access_policy_id != ""` afin d'éviter un skip silencieux).
  - Mode `dry-run` par défaut (`vpc_sc_dry_run = true`) couvrant 9 APIs critiques (`aiplatform`, `bigquery`, `storage`, `secretmanager`, `artifactregistry`, `cloudkms`, `discoveryengine`, `modelarmor`, `logging`) avec `vpc_accessible_services` intégrant `RESTRICTED-SERVICES` + APIs de plan de contrôle/observabilité (`monitoring`, `container`, `run`, `iamcredentials`, `sts`) et `vpc_sc_access_levels` optionnel.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP (Model Armor, Secret Manager, Agent Engine staging, Cloud Tasks) | `string` | `"europe-west1"` | Non |
| `model_armor_template_id` | Identifiant du template Model Armor | `string` | `"ai-foundation-guardrail"` | Non |
| `model_armor_pi_confidence_level` | Seuil détection Prompt Injection / Jailbreak (`LOW_AND_ABOVE`, `MEDIUM_AND_ABOVE`, `HIGH`) | `string` | `"LOW_AND_ABOVE"` | Non |
| `model_armor_rai_confidence_level` | Seuil des filtres Responsible AI | `string` | `"MEDIUM_AND_ABOVE"` | Non |
| `model_armor_enforcement_type` | Mode (`INSPECT_ONLY` ou `INSPECT_AND_BLOCK`) | `string` | `"INSPECT_AND_BLOCK"` | Non |
| `enable_model_armor_floor_setting` | Imposer les Floor Settings Model Armor au niveau projet (`google_model_armor_floorsetting.project_floor`) indépendamment du code applicatif | `bool` | `true` | Non |
| `model_armor_floor_integrated_services` | Services Google Cloud IA couverts par les Floor Settings (`AI_PLATFORM` et/ou `GOOGLE_MCP_SERVER`) | `list(string)` | `["AI_PLATFORM", "GOOGLE_MCP_SERVER"]` | Non |
| `secret_id` | Identifiant du secret Secret Manager | `string` | `"ai-foundation-app-config"` | Non |
| `kms_key_name` | Clé Cloud KMS (CMEK) optionnelle pour Secret Manager et bucket Agent Engine | `string` | `""` | Non |
| `enable_cmek` | Activer explicitement les blocs CMEK (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `deletion_protection` | Protection contre la suppression du secret Secret Manager | `bool` | `false` | Non |
| `secret_accessor_members` | Map de membres IAM autorisés à lire le secret (`roles/secretmanager.secretAccessor`) | `map(string)` | `{}` | Non |
| `model_armor_user_members` | Map de membres IAM autorisés sur Model Armor (`roles/modelarmor.user`), le bucket Agent Engine (`roles/storage.objectUser`) et Cloud Tasks (`roles/cloudtasks.enqueuer`) | `map(string)` | `{}` | Non |
| `enable_vpc_sc` | Activer le périmètre VPC Service Controls (exige `access_policy_id != ""`) | `bool` | `false` | Non |
| `access_policy_id` | ID numérique de la politique Access Context Manager (requis si `enable_vpc_sc = true`) | `string` | `""` | Non |
| `vpc_sc_perimeter_name` | Nom court du périmètre VPC-SC | `string` | `"ai_foundation_perimeter"` | Non |
| `vpc_sc_perimeter_title` | Titre lisible du périmètre VPC-SC | `string` | `"AI Foundation Sovereign Perimeter"` | Non |
| `vpc_sc_dry_run` | Déployer VPC-SC en mode dry-run | `bool` | `true` | Non |
| `vpc_sc_restricted_services` | Liste des 9 APIs protégées dans le périmètre | `list(string)` | `[aiplatform, bigquery, storage, secretmanager, artifactregistry, cloudkms, discoveryengine, modelarmor, logging]` | Non |
| `vpc_sc_vpc_accessible_services` | APIs accessibles depuis l'intérieur du VPC sous VPC-SC | `list(string)` | `[RESTRICTED-SERVICES, monitoring, container, run, iamcredentials, sts]` | Non |
| `vpc_sc_access_levels` | Access Levels autorisés à franchir le périmètre (requis avant enforcement) | `list(string)` | `[]` | Non |
| `enable_agent_engine_staging` | Provisionner le bucket GCS régional de staging Vertex AI Agent Engine / ADK | `bool` | `true` | Non |
| `agent_engine_staging_bucket_name` | Nom explicite du bucket de staging Agent Engine (auto-généré si vide) | `string` | `""` | Non |
| `force_destroy` | Autoriser la suppression du bucket de staging Agent Engine non vide | `bool` | `false` | Non |
| `enable_pt_smoothing_queue` | Provisionner la file Cloud Tasks de lissage Provisioned Throughput (PT) | `bool` | `true` | Non |
| `pt_queue_name` | Nom de la file Cloud Tasks de lissage PT | `string` | `"ai-foundation-pt-smoothing"` | Non |
| `pt_max_dispatches_per_second` | Débit maximal de dispatch Cloud Tasks (tâches/s, > 0) | `number` | `50` | Non |
| `pt_max_concurrent_dispatches` | Concurrence maximale de dispatch Cloud Tasks (> 0) | `number` | `20` | Non |
| `labels` | Labels FinOps | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `model_armor_template_id` | Identifiant court du template Model Armor |
| `model_armor_template_name` | Nom complet du template Model Armor |
| `model_armor_floor_setting_name` | Nom complet de la ressource Floor Setting Model Armor au niveau projet (ou `null` si inactif) |
| `model_armor_floor_setting_location` | Emplacement du Floor Setting Model Armor (`global` si actif) |
| `model_armor_floor_integrated_services` | Liste des services IA intégrés couverts par le Floor Setting Model Armor |
| `secret_id` | Identifiant court du secret Secret Manager |
| `secret_name` | Nom complet du secret Secret Manager |
| `vpc_sc_perimeter_name` | Nom complet du périmètre VPC-SC (ou `null` si inactif) |
| `agent_engine_staging_bucket_name` | Nom du bucket GCS de staging Agent Engine (si activé) |
| `agent_engine_staging_bucket_url` | URL `gs://...` du bucket de staging Agent Engine (si activé) |
| `pt_smoothing_queue_id` | Identifiant complet de la file Cloud Tasks PT smoothing (si activée) |
| `pt_smoothing_queue_name` | Nom court de la file Cloud Tasks PT smoothing (si activée) |
