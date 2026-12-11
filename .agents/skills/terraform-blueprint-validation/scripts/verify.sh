#!/usr/bin/env bash
set -euo pipefail

TERRAFORM="${TERRAFORM:-$(command -v terraform || echo "$HOME/bin/terraform")}"
if [ ! -x "$TERRAFORM" ]; then
  echo "❌ Terraform binary not found in PATH or \$HOME/bin/terraform"
  exit 1
fi

echo "🔍 [1/4] Formatting & Static Validation (Root + Modules + Examples)..."
"$TERRAFORM" fmt -check -recursive
if [ ! -d ".terraform" ]; then
  "$TERRAFORM" init -backend=false -input=false >/dev/null
fi
"$TERRAFORM" validate

PLUGIN_DIR="$(pwd)/.terraform/providers"
for dir in modules/*/ examples/*/; do
  if ls "${dir}"*.tf >/dev/null 2>&1; then
    echo "   Validating ${dir}..."
    TMP_DIR=$(mktemp -d)
    mkdir -p "${TMP_DIR}/repo"
    cp -r modules examples "${TMP_DIR}/repo/"
    (
      cd "${TMP_DIR}/repo/${dir}"
      if [ -d "$PLUGIN_DIR" ]; then
        "$TERRAFORM" init -backend=false -input=false -plugin-dir="$PLUGIN_DIR" >/dev/null
      else
        "$TERRAFORM" init -backend=false -input=false >/dev/null
      fi
      "$TERRAFORM" validate >/dev/null
    )
    rm -rf "$TMP_DIR"
  fi
done
echo "✅ Static validation passed."

echo "🔍 [2/4] Static Security & Hygiene Audit (IAM, GCS, WORM, CMEK, GTM links)..."
if grep -rnE '(allow_unauthenticated[[:space:]]*=[[:space:]]*true|--allow-unauthenticated)' examples/ modules/ scripts/ >/dev/null 2>&1; then
  echo "❌ Public unauthenticated Cloud Run exposure detected in examples/, modules/, or scripts/"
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
if ! grep -q -- '--public-access-prevention' scripts/bootstrap.sh; then
  echo "❌ Missing --public-access-prevention on tfstate bucket in scripts/bootstrap.sh"
  exit 1
fi
if grep -rnE 'projectOwner:' main.tf modules/ examples/ >/dev/null 2>&1; then
  echo "❌ Invalid BigQuery IAM member syntax 'projectOwner:<id>' detected (use 'projectOwners')"
  exit 1
fi
if grep -rnE 'file:///|/google/src/|corp\.google\.com|695831602877' README.md README-EN.md docs/ .agents/ scripts/ GEMINI.md AGENTS.md 2>/dev/null | grep -v 'scripts/verify.sh' >/dev/null 2>&1; then
  echo "❌ Internal Google link, workstation path, or raw project number detected in GTM documentation"
  exit 1
fi
if [ -f "scripts/sync-diagrams.py" ]; then
  echo "   Checking Terraform <-> Diagrams/Flygrams synchronization..."
  python3 scripts/sync-diagrams.py --check
fi
echo "✅ Security & hygiene audit passed."

if [ -d "tests" ] && ls tests/*.tftest.hcl >/dev/null 2>&1; then
  echo "🔍 [3/4] Running Mocked Terraform Unit Tests..."
  "$TERRAFORM" test -no-color
  echo "✅ Terraform unit tests passed."
else
  echo "ℹ️ [3/4] No tests/*.tftest.hcl found (skipped)."
fi

if [ "${SKIP_LIVE_PLAN:-0}" != "1" ] && command -v gcloud >/dev/null 2>&1 && [ -f "terraform.tfstate" ]; then
  echo "🔍 [4/4] Checking live GCP infrastructure drift..."
  TOKEN=$(gcloud auth print-access-token 2>/dev/null || true)
  if [ -n "$TOKEN" ]; then
    GOOGLE_OAUTH_ACCESS_TOKEN="$TOKEN" "$TERRAFORM" plan -no-color | tail -n 10
  else
    echo "ℹ️ Skipping live drift check (no active gcloud token)."
  fi
else
  echo "ℹ️ [4/4] Live drift check skipped."
fi
echo "✅ All checks passed."
