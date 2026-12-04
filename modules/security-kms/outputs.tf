output "keyring_id" {
  description = "Fully qualified resource ID of the Cloud KMS KeyRing."
  value       = google_kms_key_ring.keyring.id
}

output "keyring_name" {
  description = "Short name of the Cloud KMS KeyRing."
  value       = google_kms_key_ring.keyring.name
}

output "crypto_key_id" {
  description = "Fully qualified resource ID of the Cloud KMS CMEK CryptoKey (ready for GCS, BigQuery, Artifact Registry, Secret Manager, Backup for GKE, GKE & Cloud Run encryption)."
  value       = google_kms_crypto_key.cmek_key.id

  depends_on = [
    google_kms_crypto_key_iam_member.gcs_encrypter_decrypter,
    google_kms_crypto_key_iam_member.bq_encrypter_decrypter,
    google_kms_crypto_key_iam_member.artifact_registry_encrypter_decrypter,
    google_kms_crypto_key_iam_member.secret_manager_encrypter_decrypter,
    google_kms_crypto_key_iam_member.gke_backup_encrypter_decrypter,
    google_kms_crypto_key_iam_member.gke_encrypter_decrypter,
    google_kms_crypto_key_iam_member.cloudrun_encrypter_decrypter,
    google_kms_crypto_key_iam_member.additional_encrypter_decrypters,
  ]
}

output "crypto_key_name" {
  description = "Short name of the Cloud KMS CMEK CryptoKey."
  value       = google_kms_crypto_key.cmek_key.name
}
