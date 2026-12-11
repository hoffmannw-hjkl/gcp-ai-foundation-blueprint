#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -z "$REPO_ROOT" ] || [ ! -d "${REPO_ROOT}/.git" ]; then
  echo "❌ Not inside a Git repository."
  exit 1
fi

HOOK_DIR="${REPO_ROOT}/.git/hooks"
HOOK_PATH="${HOOK_DIR}/pre-commit"
MARKER="# gcp-ai-foundation-blueprint:diagram-sync-pre-commit"

mkdir -p "$HOOK_DIR"

if [ -f "$HOOK_PATH" ] && ! grep -q "$MARKER" "$HOOK_PATH"; then
  BACKUP_PATH="${HOOK_PATH}.bak.$(date +%Y%m%d%H%M%S)"
  cp "$HOOK_PATH" "$BACKUP_PATH"
  echo "ℹ️  Existing pre-commit hook backed up to ${BACKUP_PATH}"
fi

cat <<'HOOK_EOF' > "$HOOK_PATH"
#!/usr/bin/env bash
# gcp-ai-foundation-blueprint:diagram-sync-pre-commit
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

STAGED_FILES="$(git diff --cached --name-only --diff-filter=ACMR)"
if [ -z "$STAGED_FILES" ]; then
  exit 0
fi

NEEDS_SYNC=0
while IFS= read -r file; do
  case "$file" in
    *.tf|docs/diagrams/*|examples/03-sample-app-manifests/*)
      NEEDS_SYNC=1
      break
      ;;
  esac
done <<< "$STAGED_FILES"

if [ "$NEEDS_SYNC" -eq 1 ] && [ -f "scripts/sync-diagrams.py" ]; then
  echo "🔍 [pre-commit] Checking Terraform <-> 2D Dendrite / 3D Flygram sync..."
  if ! python3 scripts/sync-diagrams.py --check; then
    echo ""
    echo "❌ Diagram/Flygram drift detected against staged Terraform or manifest changes."
    echo "   Run: make diagrams-sync"
    echo "   Then stage docs/diagrams/foundation_blueprint.flygram.json and docs/diagrams/foundation_blueprint_v3.dendrite before committing."
    exit 1
  fi
fi
HOOK_EOF

chmod +x "$HOOK_PATH"
echo "✅ Installed idempotent pre-commit hook at ${HOOK_PATH}"
