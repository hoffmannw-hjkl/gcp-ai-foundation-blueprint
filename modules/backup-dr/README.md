# Module: Backup & Disaster Recovery (Backup and DR Service) 🛡️

Ce module implémente la résilience d'infrastructure et la protection de l'état applicatif selon les recommandations **Google Cloud Well-Architected Reliability Pillar** et le pattern éprouvé de **CivicLens** (provider `google-beta` pour les coffres et plans Backup & DR) :

1. **Vaults Immuables (WORM Lock — Write Once Read Many)** :
   - **Vault Opérationnel Quotidien** (`google_backup_dr_backup_vault.vault_daily`) : verrouillage de rétention minimale (`daily_retention_days`, ex. 7 jours) dans la région primaire (`europe-west1`), restriction d'accès `vault_access_restriction = "WITHIN_PROJECT"` et `vault_effective_time` optionnel pour verrouillage irrévocable en production.
   - **Vault Géo-Redondant (DR)** (`google_backup_dr_backup_vault.vault_geo_dr`) : rétention cross-région (`weekly_retention_weeks`, ex. 4 semaines) dans la région de repli (`europe-west4`), immunisant les sauvegardes contre les corruptions logiques et ransomwares.
2. **Sauvegarde de l'État Applicatif (Backup for GKE)** :
   - Planification automatisée (`google_gke_backup_backup_plan.app_backup_plan`, cron `0 2 * * *` par défaut) couvrant manifests Kubernetes, Secrets (chiffrables CMEK via `enable_cmek` / `kms_key_name`) et volumes persistants (PVCs) sur tous les namespaces.
   - Rétention verrouillable via `gke_backup_delete_lock_days` (recommandé `7` en Profil B) et `gke_backup_retention_locked`.
3. **Sauvegarde Compute Engine VM (Plan Quotidien & Association Bastion)** :
   - Lorsque `enable_bastion_backup = true`, provisionne le plan quotidien `google_backup_dr_backup_plan.vm_daily` (`compute.googleapis.com/Instance`, fenêtre 02h–06h UTC, stocké dans `vault_daily`) et l'associe automatiquement à l'instance Bastion via `google_backup_dr_backup_plan_association.bastion_daily` (`bastion_instance_id`).

---

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP primaire pour les sauvegardes opérationnelles | `string` | `"europe-west1"` | Non |
| `dr_region` | Région GCP secondaire pour le coffre DR géo-redondant | `string` | `"europe-west4"` | Non |
| `vault_prefix` | Préfixe de nommage des coffres et plans de sauvegarde | `string` | `"ai-demo"` | Non |
| `daily_retention_days` | Durée de rétention minimale imposée pour le coffre quotidien (jours) | `number` | `7` | Non |
| `weekly_retention_weeks` | Durée de rétention minimale imposée pour le coffre DR (semaines) | `number` | `4` | Non |
| `enable_geo_vault` | Créer le coffre géo-redondant dans `dr_region` | `bool` | `true` | Non |
| `enable_gke_workload_backup` | Provisionner le plan Backup for GKE (`google_gke_backup_backup_plan`) | `bool` | `true` | Non |
| `gke_cluster_id` | Identifiant complet du cluster GKE protégé par Backup for GKE | `string` | `""` | Non |
| `gke_backup_cron` | Planning cron des sauvegardes applicatives GKE | `string` | `"0 2 * * *"` | Non |
| `gke_backup_retention_days` | Durée de conservation des sauvegardes GKE (jours) | `number` | `30` | Non |
| `gke_backup_delete_lock_days` | Verrouillage minimal anti-suppression des sauvegardes GKE (`0`–`365` jours ; `7` recommandé en Profil B) | `number` | `0` | Non |
| `gke_backup_retention_locked` | Verrouiller irrévocablement la politique de rétention Backup for GKE | `bool` | `false` | Non |
| `vault_effective_time` | Horodatage RFC3339 à partir duquel la rétention WORM du coffre devient irrévocable (`null` en sandbox) | `string` | `null` | Non |
| `vault_access_restriction` | Restriction d'accès sur les coffres (`WITHIN_PROJECT`, `WITHIN_ORGANIZATION`, `UNRESTRICTED`, `WITHIN_ORG_BUT_UNRESTRICTED_FOR_BA`) | `string` | `"WITHIN_PROJECT"` | Non |
| `vault_force_update` | Autoriser la mise à jour forcée des propriétés du coffre (`false` par défaut) | `bool` | `false` | Non |
| `kms_key_name` | Clé Cloud KMS régionale (CMEK) chiffrant les sauvegardes Backup for GKE (dont Secrets) | `string` | `""` | Non |
| `enable_cmek` | Activer explicitement le chiffrement CMEK Backup for GKE (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `enable_bastion_backup` | Provisionner le plan quotidien Backup & DR VM (`vm_daily`) et l'associer au Bastion (`bastion_daily`) | `bool` | `false` | Non |
| `bastion_instance_id` | ID complet ou `self_link` de la VM Bastion protégée par `bastion_daily` | `string` | `""` | Non |
| `bastion_zone` | Zone GCP de la VM Bastion cible (doit résider dans `region`) | `string` | `"europe-west1-b"` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `daily_vault_id` | Identifiant du coffre opérationnel quotidien (`vault_daily`) |
| `geo_dr_vault_id` | Identifiant du coffre géo-redondant DR (`vault_geo_dr`, ou `null`) |
| `gke_backup_plan_id` | Identifiant du plan Backup for GKE (`app_backup_plan`, ou `null`) |
| `vm_backup_plan_id` | Identifiant du plan quotidien Backup & DR VM (`vm_daily`, si `enable_bastion_backup = true`) |
| `bastion_backup_association_id` | Identifiant de l'association Backup & DR du Bastion (`bastion_daily`, si `enable_bastion_backup = true`) |

---

## 💻 Exemple d'Utilisation

```hcl
module "backup_dr" {
  source = "./modules/backup-dr"

  project_id                  = var.project_id
  region                      = "europe-west1"
  dr_region                   = "europe-west4"
  vault_prefix                = "ai-demo"
  daily_retention_days        = 7
  weekly_retention_weeks      = 4
  enable_geo_vault            = true
  enable_gke_workload_backup  = true
  gke_cluster_id              = module.gke[0].cluster_id
  gke_backup_delete_lock_days = 7
  gke_backup_retention_locked = true
  enable_bastion_backup       = true
  bastion_instance_id         = module.bastion[0].instance_self_link
  bastion_zone                = "europe-west1-b"
}
```
