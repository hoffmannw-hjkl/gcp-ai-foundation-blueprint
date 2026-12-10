# Module Cloud KMS CMEK (`modules/security-kms`)

Ce module provisionne une infrastructure de chiffrement géré par le client (**CMEK — Customer-Managed Encryption Keys**) avec rotation automatique tous les 90 jours (`7776000s`), niveau de protection `SOFTWARE` ou **`HSM`** (FIPS 140-2 Level 3), et attributions IAM strictement scopées à la clé pour l'ensemble des agents de service Google Cloud de la zone d'atterrissage.

## 🌟 Fonctionnalités

- **Activation API contrôlée** : Active `cloudkms.googleapis.com` sans désactivation destructive ; l'activation des APIs sœurs (`storage`, `bigquery`, `artifactregistry`, `secretmanager`, `gkebackup`, `container`, `run`) est pilotée par `manage_sibling_service_apis` (`true` par défaut en usage autonome, `false` en composition racine afin d'éviter la duplication de ressources `google_project_service`).
- **KeyRing & CryptoKey Régional** : Déploie un trousseau régional (`var.region`) et une clé symétrique (`GOOGLE_SYMMETRIC_ENCRYPTION`) avec `protection_level` configurable (`SOFTWARE` par défaut ou `HSM`) et `destroy_scheduled_duration` (30 jours par défaut, validé entre 24h et 120j).
- **Rotation Automatique (90 jours)** : `rotation_period = "7776000s"` conforme aux exigences souveraines (SecNumCloud / DORA).
- **IAM Scopé à la Clé (Service Agents provisionnés déterministement)** : Attribue `roles/cloudkms.cryptoKeyEncrypterDecrypter` directement via `google_kms_crypto_key_iam_member` aux agents de service Cloud Storage et BigQuery par défaut, et sur activation aux agents Artifact Registry (`enable_artifact_registry_cmek`), Secret Manager (`enable_secret_manager_cmek`), Backup for GKE (`enable_gke_backup_cmek`), GKE (`enable_gke_cmek`), Cloud Run (`enable_cloudrun_cmek`), Compute Engine / Bastion (`enable_bastion_cmek`, `service-<project_number>@compute-system.iam.gserviceaccount.com`), ainsi qu'aux membres optionnels déclarés dans `additional_encrypter_decrypter_members`.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP du KeyRing et de la clé CMEK | `string` | `"europe-west1"` | Non |
| `keyring_name` | Nom du Cloud KMS KeyRing | `string` | `"ai-foundation-keyring"` | Non |
| `key_name` | Nom de la clé symétrique CryptoKey | `string` | `"ai-foundation-cmek"` | Non |
| `rotation_period` | Période de rotation automatique en secondes (`90j = 7776000s`) | `string` | `"7776000s"` | Non |
| `destroy_scheduled_duration` | Délai avant destruction définitive des versions (`86400s` à `10368000s`) | `string` | `"2592000s"` | Non |
| `protection_level` | Niveau de protection des versions de clé (`SOFTWARE` ou `HSM`) | `string` | `"SOFTWARE"` | Non |
| `enable_artifact_registry_cmek` | Autoriser l'agent de service Artifact Registry sur la clé CMEK | `bool` | `false` | Non |
| `enable_secret_manager_cmek` | Autoriser l'agent de service Secret Manager sur la clé CMEK | `bool` | `false` | Non |
| `enable_gke_backup_cmek` | Autoriser l'agent de service Backup for GKE sur la clé CMEK | `bool` | `false` | Non |
| `enable_gke_cmek` | Autoriser l'agent de service GKE (`container.googleapis.com`) sur la clé CMEK | `bool` | `false` | Non |
| `enable_cloudrun_cmek` | Autoriser l'agent de service Cloud Run (`run.googleapis.com`) sur la clé CMEK | `bool` | `false` | Non |
| `enable_bastion_cmek` | Autoriser l'agent de service Compute Engine (`compute-system`) pour le disque de démarrage chiffré CMEK du Bastion | `bool` | `false` | Non |
| `manage_sibling_service_apis` | Activer les APIs sœurs dans ce module (`true` en autonome, `false` si gérées par les modules frères) | `bool` | `true` | Non |
| `additional_encrypter_decrypter_members` | Map de membres IAM additionnels autorisés à chiffrer/déchiffrer | `map(string)` | `{}` | Non |
| `labels` | Labels FinOps attachés à la CryptoKey | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `keyring_id` | Identifiant complet du Cloud KMS KeyRing |
| `keyring_name` | Nom court du Cloud KMS KeyRing |
| `crypto_key_id` | Identifiant complet de la clé CMEK (prêt pour GCS, BigQuery, Artifact Registry, Secret Manager, Backup for GKE, GKE, Cloud Run et Compute Engine) |
| `crypto_key_name` | Nom court de la clé CMEK |
| `crypto_key_protection_level` | Niveau de protection configuré sur la clé (`SOFTWARE` ou `HSM`) |
