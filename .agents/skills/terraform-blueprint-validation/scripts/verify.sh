#!/usr/bin/env bash
set -euo pipefail

TERRAFORM="${TERRAFORM:-$(command -v terraform || echo "$HOME/bin/terraform")}"
if [ ! -x "$TERRAFORM" ]; then
  echo "❌ Terraform binary not found in PATH or \$HOME/bin/terraform"
  exit 1
fi

echo "🔍 [1/3] Formatting & Static Validation..."
"$TERRAFORM" fmt -check -recursive
if [ ! -d ".terraform" ]; then
  "$TERRAFORM" init -backend=false -input=false >/dev/null
fi
"$TERRAFORM" validate
echo "✅ Static validation passed."

echo "🔍 [2/3] Static Security & Hygiene Audit (IAM, GCS, WORM, GTM links)..."
if grep -rnE 'allow_unauthenticated\s*=\s*true' examples/ modules/ >/dev/null 2>&1; then
  echo "❌ Public unauthenticated Cloud Run exposure detected in examples/ or modules/"
  exit 1
fi
if ! grep -q 'backup_minimum_enforced_retention_duration' modules/backup-dr/main.tf; then
  echo "❌ Missing WORM retention lock in modules/backup-dr/main.tf"
  exit 1
fi
if ! grep -q 'public_access_prevention\s*=\s*"enforced"' modules/data-ai-foundation/main.tf; then
  echo "❌ Missing GCS public_access_prevention = enforced in modules/data-ai-foundation/main.tf"
  exit 1
fi
if grep -rn 'file:///' README.md README-EN.md docs/ >/dev/null 2>&1; then
  echo "❌ Workstation file:/// link detected in Markdown documentation"
  exit 1
fi
echo "✅ Security & hygiene audit passed."

if [ "${SKIP_LIVE_PLAN:-0}" != "1" ] && command -v gcloud >/dev/null 2>&1 && [ -f "terraform.tfstate" ]; then
  echo "🔍 [3/3] Checking live GCP infrastructure drift..."
  TOKEN=$(gcloud auth print-access-token 2>/dev/null || true)
  if [ -n "$TOKEN" ]; then
    GOOGLE_OAUTH_ACCESS_TOKEN="$TOKEN" "$TERRAFORM" plan -no-color | tail -n 10
  else
    echo "ℹ️ Skipping live drift check (no active gcloud token)."
  fi
else
  echo "ℹ️ [3/3] Live drift check skipped."
fi
echo "✅ All checks passed."
