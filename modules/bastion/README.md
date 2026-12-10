# Module Bastion Host (`modules/bastion`)

Ce module déploie une machine virtuelle d'administration privée (**Bastion / Jumpbox**) sous Debian 13 (Shielded VM, disque de démarrage `pd-balanced` chiffrable par CMEK), conçue pour opérer les clusters GKE privés et interroger les services internes sans jamais exposer d'adresse IP publique sur Internet (conformité stricte aux règles Argolis).

## 🌟 Fonctionnalités

- **Zéro IP Publique & Shielded VM (Argolis Ready)** :
  - La machine virtuelle ne possède aucun bloc `access_config` et active Secure Boot, vTPM et Integrity Monitoring.
- **Disque de Démarrage CMEK & `pd-balanced`** :
  - Disque persistant de 30 Go de type `boot_disk_type = "pd-balanced"` par défaut (`pd-standard`, `pd-balanced`, `pd-ssd`, `hyperdisk-balanced`).
  - Support du chiffrement CMEK (`enable_cmek` + `kms_key_name`) via l'agent de service Compute Engine, avec exposition de `boot_disk_kms_key_self_link` et `instance_self_link` (utilisé par `modules/backup-dr` pour le plan de sauvegarde VM).
- **Accès Sécurisé Identity-Aware Proxy (IAP) ciblé sur le Service Account** :
  - Toutes les sessions SSH et les tunnels TCP sont encapsulés et authentifiés via Google IAP (`35.235.240.0/20`, port TCP `22`).
  - Option `create_iap_firewall_rule = true` pour créer une règle pare-feu dédiée ciblant directement `target_service_accounts = [bastion_sa]` (avec logs `INCLUDE_ALL_METADATA`), sans dépendance aux network tags.
- **OS Login Enforcé** :
  - `enable-oslogin = TRUE` : Authentification centralisée basée sur les identités IAM de Google Cloud (pas de clés SSH statiques dans les métadonnées).
- **Outillage DevOps & IA Préinstallé** :
  - Script d'amorçage automatique (`metadata_startup_script`) installant :
    - `kubectl` et `google-cloud-cli-gke-gcloud-auth-plugin`
    - `tinyproxy` (écoutant strictement sur `127.0.0.1:8888` pour le transfert de port local via tunnel SSH IAP)
    - `git`, `jq`, `curl`
- **Compte de Service Moindre Privilège** :
  - Permissions strictement limitées à la télémétrie (`roles/logging.logWriter` et `roles/monitoring.metricWriter`, scopes `logging.write` et `monitoring.write`).
  - Aucun rôle applicatif/GKE (`roles/container.developer`, `roles/aiplatform.user`) n'est attribué au SA de la VM : les opérateurs humains s'authentifient à GKE avec leur propre identité IAM (OS Login / `gcloud auth login`) afin de préserver la traçabilité d'audit.

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `zone` | Zone GCP pour héberger la VM (ex: `europe-west1-b`) | `string` | `"europe-west1-b"` | Non |
| `bastion_name` | Nom de l'instance Compute Engine | `string` | `"ai-foundation-bastion"` | Non |
| `subnet_id` | ID ou self_link du sous-réseau où attacher la VM | `string` | - | **Oui** |
| `machine_type` | Type de machine Compute Engine | `string` | `"e2-small"` | Non |
| `enable_tinyproxy` | Activer et configurer `tinyproxy` sur `127.0.0.1:8888` | `bool` | `true` | Non |
| `extra_tags` | Tags réseau additionnels pour la VM | `list(string)` | `[]` | Non |
| `network_id` | ID ou self_link du réseau VPC (requis si `create_iap_firewall_rule = true`) | `string` | `""` | Non |
| `create_iap_firewall_rule` | Créer la règle pare-feu IAP SSH (TCP/22) ciblée sur le SA du Bastion | `bool` | `false` | Non |
| `enable_firewall_logs` | Activer la télémétrie `INCLUDE_ALL_METADATA` sur la règle pare-feu IAP | `bool` | `true` | Non |
| `enable_cmek` | Activer explicitement le chiffrement CMEK sur le disque de démarrage (`null` = auto si `kms_key_name` non vide) | `bool` | `null` | Non |
| `kms_key_name` | Identifiant de la clé Cloud KMS CryptoKey (CMEK) pour chiffrer le disque de démarrage | `string` | `""` | Non |
| `boot_disk_type` | Type de disque persistant (`pd-standard`, `pd-balanced`, `pd-ssd`, `hyperdisk-balanced`) | `string` | `"pd-balanced"` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `instance_id` | Identifiant de l'instance Bastion |
| `instance_self_link` | URI `self_link` de l'instance Bastion (raccordement au plan Backup & DR VM) |
| `instance_name` | Nom de l'instance Bastion |
| `boot_disk_kms_key_self_link` | Clé Cloud KMS configurée sur le disque de démarrage (ou `null` si chiffrement Google-managed) |
| `private_ip` | Adresse IPv4 interne de la VM |
| `service_account_email` | Email du compte de service de la VM |
| `ssh_iap_command` | Commande `gcloud` prête à copier-coller pour se connecter en SSH via IAP |

## 💡 Connexion au Bastion

Pour vous connecter au bastion privé depuis votre poste de travail :

```bash
gcloud compute ssh ai-foundation-bastion \
  --zone europe-west1-b \
  --project MON_PROJECT_ID \
  --tunnel-through-iap
```

Pour relayer le proxy HTTP `tinyproxy` (`127.0.0.1:8888`) via un tunnel SSH IAP sécurisé :

```bash
gcloud compute ssh ai-foundation-bastion \
  --zone europe-west1-b \
  --project MON_PROJECT_ID \
  --tunnel-through-iap \
  -- -N -L 8888:127.0.0.1:8888
```
