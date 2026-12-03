# Module AI Governance (`modules/ai-governance`)

Ce module fournit la couche de **gouvernance IA souveraine** pour les déploiements d'entreprise Google Cloud : garde-fous LLM (**Model Armor**), gestion régionale de secrets (**Secret Manager**), activation **Discovery Engine** et périmètre anti-exfiltration **VPC Service Controls** optionnel.

## 🌟 Fonctionnalités

- **APIs Gouvernance & Search** : Active `modelarmor.googleapis.com`, `secretmanager.googleapis.com` et `discoveryengine.googleapis.com`.
- **Model Armor (`google_model_armor_template`)** :
  - Protection anti-injection de prompt et jailbreak (`pi_and_jailbreak_filter_settings`).
  - Filtrage des URIs malveillantes (`malicious_uri_filter_settings`).
  - Détection de données sensibles (SDP / DLP `basic_config`).
  - Filtres Responsible AI (`DANGEROUS`, `HATE_SPEECH`, `HARASSMENT`, `SEXUALLY_EXPLICIT`).
  - Journalisation complète des opérations de sanitization (`log_sanitize_operations = true`).
- **Secret Manager Régional (`google_secret_manager_secret`)** :
  - Réplication `user_managed` ancrée dans `var.region` avec chiffrement CMEK optionnel (`kms_key_name`) et IAM scopé (`roles/secretmanager.secretAccessor`).
- **VPC Service Controls Optionnel (`google_access_context_manager_service_perimeter`)** :
  - Activé uniquement si `enable_vpc_sc = true` **et** `access_policy_id != ""` afin de ne jamais bloquer les sandboxes Argolis dépourvues de privilèges Organization Admin.
  - Mode `dry-run` par défaut (`vpc_sc_dry_run = true`) couvrant Vertex AI, BigQuery, Cloud Storage, Secret Manager et Artifact Registry.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP (Model Armor & réplication Secret Manager) | `string` | `"europe-west1"` | Non |
| `model_armor_template_id` | Identifiant du template Model Armor | `string` | `"ai-foundation-guardrail"` | Non |
| `model_armor_pi_confidence_level` | Seuil détection Prompt Injection / Jailbreak | `string` | `"LOW_AND_ABOVE"` | Non |
| `model_armor_rai_confidence_level` | Seuil des filtres Responsible AI | `string` | `"MEDIUM_AND_ABOVE"` | Non |
| `model_armor_enforcement_type` | Mode (`INSPECT_ONLY` ou `INSPECT_AND_BLOCK`) | `string` | `"INSPECT_AND_BLOCK"` | Non |
| `secret_id` | Identifiant du secret Secret Manager | `string` | `"ai-foundation-app-config"` | Non |
| `kms_key_name` | Clé Cloud KMS (CMEK) optionnelle | `string` | `""` | Non |
| `deletion_protection` | Protection contre la suppression du secret | `bool` | `false` | Non |
| `secret_accessor_members` | Map de membres IAM autorisés à lire le secret | `map(string)` | `{}` | Non |
| `enable_vpc_sc` | Activer le périmètre VPC Service Controls | `bool` | `false` | Non |
| `access_policy_id` | ID numérique de la politique Access Context Manager | `string` | `""` | Non |
| `vpc_sc_perimeter_name` | Nom court du périmètre VPC-SC | `string` | `"ai_foundation_perimeter"` | Non |
| `vpc_sc_perimeter_title` | Titre lisible du périmètre VPC-SC | `string` | `"AI Foundation Sovereign Perimeter"` | Non |
| `vpc_sc_dry_run` | Déployer VPC-SC en mode dry-run | `bool` | `true` | Non |
| `vpc_sc_restricted_services` | Liste des APIs protégées dans le périmètre | `list(string)` | `[aiplatform, bigquery, storage, secretmanager, artifactregistry]` | Non |
| `labels` | Labels FinOps | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `model_armor_template_id` | Identifiant court du template Model Armor |
| `model_armor_template_name` | Nom complet du template Model Armor |
| `secret_id` | Identifiant court du secret Secret Manager |
| `secret_name` | Nom complet du secret Secret Manager |
| `vpc_sc_perimeter_name` | Nom complet du périmètre VPC-SC (ou `null` si inactif) |
