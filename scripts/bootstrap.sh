#!/usr/bin/env bash
# ==============================================================================
# scripts/bootstrap.sh
#
# Bootstrap un projet GCP pour héberger la fondation d'infrastructure AI :
# - Active toutes les APIs requises (Compute, GKE, Vertex AI, BigQuery, etc.)
# - Crée le bucket de backend Terraform sécurisé (UBLA, PAP, versioning, CMEK optionnel)
# - Affiche la configuration backend à inclure dans versions.tf
# ==============================================================================

set -euo pipefail

PROJECT_ID="${1:-$(gcloud config get-value project 2>/dev/null || true)}"
REGION="${2:-europe-west1}"
KMS_KEY_NAME="${3:-${KMS_KEY_NAME:-}}"

if [ -z "$PROJECT_ID" ]; then
  echo "❌ Erreur: PROJECT_ID introuvable. Spécifiez-le en argument :"
  echo "   Usage: $0 <PROJECT_ID> [REGION] [KMS_KEY_NAME]"
  exit 1
fi

echo "🚀 Démarrage du bootstrap GCP AI Foundation sur le projet : $PROJECT_ID ($REGION)..."

# 1. Activation des APIs requises
echo "📦 1/2 Activation des APIs Google Cloud..."
gcloud services enable \
  compute.googleapis.com \
  container.googleapis.com \
  aiplatform.googleapis.com \
  bigquery.googleapis.com \
  storage.googleapis.com \
  logging.googleapis.com \
  monitoring.googleapis.com \
  iap.googleapis.com \
  servicenetworking.googleapis.com \
  vpcaccess.googleapis.com \
  run.googleapis.com \
  billingbudgets.googleapis.com \
  backupdr.googleapis.com \
  gkebackup.googleapis.com \
  artifactregistry.googleapis.com \
  cloudkms.googleapis.com \
  secretmanager.googleapis.com \
  modelarmor.googleapis.com \
  discoveryengine.googleapis.com \
  accesscontextmanager.googleapis.com \
  dns.googleapis.com \
  cloudtasks.googleapis.com \
  networkservices.googleapis.com \
  networksecurity.googleapis.com \
  dlp.googleapis.com \
  cloudresourcemanager.googleapis.com \
  iam.googleapis.com \
  --project="$PROJECT_ID"

echo "✅ APIs activées avec succès."

# 2. Création du Bucket GCS pour l'état Terraform
STATE_BUCKET="${PROJECT_ID}-tfstate-ai-foundation"
echo "🪣 2/2 Vérification et création du bucket d'état Terraform : gs://${STATE_BUCKET}..."

if ! gcloud storage buckets describe "gs://${STATE_BUCKET}" --project="$PROJECT_ID" &>/dev/null; then
  CREATE_ARGS=(
    --project="$PROJECT_ID"
    --location="$REGION"
    --uniform-bucket-level-access
    --public-access-prevention
    --default-storage-class=STANDARD
  )
  if [ -n "$KMS_KEY_NAME" ]; then
    CREATE_ARGS+=(--default-encryption-key="$KMS_KEY_NAME")
  fi

  gcloud storage buckets create "gs://${STATE_BUCKET}" "${CREATE_ARGS[@]}"

  # Activer le versioning et limiter la rétention des anciennes versions d'état
  gcloud storage buckets update "gs://${STATE_BUCKET}" --versioning
  LIFECYCLE_FILE=$(mktemp)
  trap 'rm -f "$LIFECYCLE_FILE"' EXIT
  cat > "$LIFECYCLE_FILE" <<'EOF'
{
  "rule": [
    {
      "action": {"type": "Delete"},
      "condition": {"numNewerVersions": 10, "isLive": false}
    }
  ]
}
EOF
  gcloud storage buckets update "gs://${STATE_BUCKET}" --lifecycle-file="$LIFECYCLE_FILE"
  if [ -n "$KMS_KEY_NAME" ]; then
    echo "✅ Bucket gs://${STATE_BUCKET} créé avec UBLA, Public Access Prevention, Versioning, Lifecycle et CMEK."
  else
    echo "✅ Bucket gs://${STATE_BUCKET} créé avec UBLA, Public Access Prevention, Versioning et Lifecycle."
  fi
else
  echo "ℹ️ Le bucket gs://${STATE_BUCKET} existe déjà."
fi

echo ""
echo "======================================================================"
echo "🎉 Bootstrap terminé ! Vous pouvez configurer votre backend Terraform :"
echo "======================================================================"
echo "Dans versions.tf (ou backend.tf) :"
echo "terraform {"
echo "  backend \"gcs\" {"
echo "    bucket = \"${STATE_BUCKET}\""
echo "    prefix = \"ai-foundation/state\""
echo "  }"
echo "}"
echo "======================================================================"
