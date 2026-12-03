# Module Cloud KMS CMEK (`modules/security-kms`)

Ce module provisionne une infrastructure de chiffrement géré par le client (**CMEK — Customer-Managed Encryption Keys**) avec rotation automatique tous les 90 jours (`7776000s`) et attributions IAM strictement scopées à la clé pour les agents de service Cloud Storage et BigQuery.

## 🌟 Fonctionnalités

- **Activation API** : Active `cloudkms.googleapis.com` sans désactivation destructive.
- **KeyRing & CryptoKey Régional** : Déploie un trousseau régional (`var.region`) et une clé symétrique (`GOOGLE_SYMMETRIC_ENCRYPTION`) compatible `SOFTWARE` ou `HSM`.
- **Rotation Automatique (90 jours)** : `rotation_period = "7776000s"` conforme aux exigences souveraines (SecNumCloud / DORA).
- **IAM Scopé à la Clé** : Attribue `roles/cloudkms.cryptoKeyEncrypterDecrypter` directement via `google_kms_crypto_key_iam_member` aux agents de service Cloud Storage et BigQuery (ainsi qu'aux membres optionnels déclarés dans `additional_encrypter_decrypter_members`).

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP du KeyRing et de la clé CMEK | `string` | `"europe-west1"` | Non |
| `keyring_name` | Nom du Cloud KMS KeyRing | `string` | `"ai-foundation-keyring"` | Non |
| `key_name` | Nom de la clé symétrique CryptoKey | `string` | `"ai-foundation-cmek"` | Non |
| `rotation_period` | Période de rotation automatique en secondes | `string` | `"7776000s"` | Non |
| `protection_level` | Niveau de protection (`SOFTWARE` ou `HSM`) | `string` | `"SOFTWARE"` | Non |
| `additional_encrypter_decrypter_members` | Map de membres IAM additionnels autorisés à chiffrer/déchiffrer | `map(string)` | `{}` | Non |
| `labels` | Labels FinOps attachés à la CryptoKey | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `keyring_id` | Identifiant complet du Cloud KMS KeyRing |
| `keyring_name` | Nom court du Cloud KMS KeyRing |
| `crypto_key_id` | Identifiant complet de la clé CMEK (prêt pour GCS, BigQuery, Artifact Registry et Secret Manager) |
| `crypto_key_name` | Nom court de la clé CMEK |
