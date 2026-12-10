# Module Artifact Registry (`modules/artifact-registry`)

Ce module provisionne un dépôt Docker régional **Google Cloud Artifact Registry** prêt pour le déploiement d'applications IA sur GKE Autopilot et Cloud Run v2, incluant des politiques de nettoyage automatiques (FinOps), un chiffrement CMEK optionnel et des droits IAM scopés au dépôt.

## 🌟 Fonctionnalités

- **Dépôt Docker Régional** : Déployé dans `var.region` (`europe-west1-docker.pkg.dev/...`) pour éliminer les latences et coûts d'egress inter-régions.
- **Politiques de Nettoyage FinOps (`cleanup_policies`)** :
  - Suppression automatique des couches non taguées (`UNTAGGED`) de plus de `untagged_retention_days` jours (défaut : 30j).
  - Conservation garantie des `keep_recent_versions_count` versions les plus récentes (défaut : 10).
- **Sécurité Supply-Chain** : Support `immutable_tags` et chiffrement CMEK (`kms_key_name`).
- **IAM Scopé au Dépôt** : Attribue `roles/artifactregistry.reader` uniquement aux comptes de service GKE et Cloud Run activés via `google_artifact_registry_repository_iam_member`.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP du dépôt Artifact Registry | `string` | `"europe-west1"` | Non |
| `repository_id` | Identifiant court du dépôt Docker | `string` | `"ai-apps"` | Non |
| `description` | Description du dépôt | `string` | `"Regional Docker registry..."` | Non |
| `kms_key_name` | Clé Cloud KMS (CMEK) optionnelle | `string` | `""` | Non |
| `immutable_tags` | Interdire l'écrasement des tags existants | `bool` | `false` | Non |
| `cleanup_policy_dry_run` | Exécuter les règles de nettoyage en mode dry-run | `bool` | `false` | Non |
| `untagged_retention_days` | Durée de rétention des images non taguées (jours) | `number` | `30` | Non |
| `keep_recent_versions_count` | Nombre de versions récentes à préserver | `number` | `10` | Non |
| `reader_members` | Map de membres IAM autorisés en lecture sur le dépôt | `map(string)` | `{}` | Non |
| `labels` | Labels FinOps attachés au dépôt | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `repository_id` | Identifiant court du dépôt Artifact Registry |
| `repository_name` | Nom de ressource complet du dépôt |
| `repository_url` | URL Docker complète (`<region>-docker.pkg.dev/<project_id>/<repository_id>`) |
| `immutable_tags_enabled` | Indique si l'immutabilité des tags d'images Docker est activée sur le dépôt |
