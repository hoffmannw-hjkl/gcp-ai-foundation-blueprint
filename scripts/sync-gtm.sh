#!/usr/bin/env bash
# ==============================================================================
# scripts/sync-gtm.sh
#
# Synchronise les commits locaux vers le dépôt officiel cloud-gtm/gcp-ai-foundation-blueprint
# via une Pull Request vérifiée par CI (ou ouverte sans merge avec --no-merge).
# ==============================================================================

set -euo pipefail

TARGET_REPO="cloud-gtm/gcp-ai-foundation-blueprint"
TARGET_BRANCH="main"
DEFAULT_THRESHOLD=5
FORCE=false
NO_MERGE=false

for arg in "$@"; do
  case "$arg" in
    -f|--force)
      FORCE=true
      ;;
    --no-merge)
      NO_MERGE=true
      ;;
    -h|--help)
      echo "Usage: $0 [-f|--force] [--no-merge]"
      echo "  -f, --force    Synchronise immédiatement sans attendre le seuil de $DEFAULT_THRESHOLD commits"
      echo "  --no-merge     Crée la Pull Request sans la fusionner automatiquement"
      exit 0
      ;;
    *)
      echo "❌ Option inconnue : $arg"
      echo "   Usage: $0 [-f|--force] [--no-merge]"
      exit 1
      ;;
  esac
done

if ! command -v gh &>/dev/null; then
  echo "❌ Erreur: 'gh' (GitHub CLI) n'est pas installé ou introuvable dans le PATH."
  exit 1
fi

if ! git remote | grep -q "^gtm$"; then
  echo "ℹ️ Le remote 'gtm' n'est pas encore configuré."
  echo "   Configurez-le vers le dépôt officiel avec :"
  echo "   git remote add gtm https://github.com/$TARGET_REPO.git"
  exit 0
fi

echo "🔍 Vérification de l'état de synchronisation avec $TARGET_REPO..."
git fetch gtm "$TARGET_BRANCH" --quiet 2>/dev/null || {
  echo "⚠️ Impossible de contacter le remote 'gtm'. Vérifiez vos droits d'accès ou que le dépôt a bien été créé."
  exit 1
}

PENDING_COUNT=$(git rev-list --count "gtm/$TARGET_BRANCH..HEAD")

if [ "$PENDING_COUNT" -eq 0 ]; then
  echo "✅ Aucun commit en attente. Votre branche locale est déjà synchronisée avec $TARGET_REPO ($TARGET_BRANCH)."
  exit 0
fi

echo "📊 Commits locaux en attente de synchronisation vers GTM : $PENDING_COUNT (seuil : $DEFAULT_THRESHOLD)"

if [ "$PENDING_COUNT" -lt "$DEFAULT_THRESHOLD" ] && [ "$FORCE" = false ]; then
  echo "ℹ️ Le seuil de $DEFAULT_THRESHOLD commits n'est pas encore atteint ($PENDING_COUNT/$DEFAULT_THRESHOLD)."
  echo "   Les commits restent enregistrés localement et sur votre repo GitHub personnel."
  echo "   Pour forcer la synchronisation immédiate vers GTM, lancez : $0 --force"
  exit 0
fi

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BRANCH_NAME="sync/batch-${TIMESTAMP}"
LATEST_SUBJECT=$(git log -1 --format="%s")

if [ "$PENDING_COUNT" -eq 1 ]; then
  PR_TITLE="$LATEST_SUBJECT"
else
  PR_TITLE="sync: batch sync of $PENDING_COUNT commits (${LATEST_SUBJECT})"
fi

PR_BODY="## Synchronisation automatique des commits par lot ($PENDING_COUNT commits)

### Liste des commits inclus :
$(git log --format="- %h %s (%an)" "gtm/$TARGET_BRANCH..HEAD")

---
*Généré et synchronisé via \`scripts/sync-gtm.sh\`.*"

echo "🚀 Préparation de la synchronisation vers $TARGET_REPO..."
echo "   Branche temporaire : $BRANCH_NAME"
echo "   Titre de la PR      : $PR_TITLE"

git push gtm "HEAD:refs/heads/$BRANCH_NAME" --quiet

PR_URL=$(gh pr create \
  --repo="$TARGET_REPO" \
  --base="$TARGET_BRANCH" \
  --head="$BRANCH_NAME" \
  --title="$PR_TITLE" \
  --body="$PR_BODY")

echo "🔗 PR créée : $PR_URL"

if [ "$NO_MERGE" = true ]; then
  echo "ℹ️ Mode --no-merge actif : la PR reste ouverte pour revue et validation CI."
  exit 0
fi

ALLOW_AUTO_MERGE=$(gh api "repos/$TARGET_REPO" --jq '.allow_auto_merge' 2>/dev/null || echo "false")

if [ "$ALLOW_AUTO_MERGE" = "true" ]; then
  echo "⚡ Activation de l'auto-merge (attente des checks requis sur GitHub)..."
  gh pr merge "$PR_URL" --repo="$TARGET_REPO" --auto --merge --delete-branch
else
  echo "⏳ Attente des checks CI sur la PR (allow_auto_merge=false sur $TARGET_REPO)..."
  CHECKS_COUNT=0
  for _ in 1 2 3; do
    CHECKS_COUNT=$(gh pr view "$PR_URL" --repo="$TARGET_REPO" --json statusCheckRollup --jq '.statusCheckRollup | length' 2>/dev/null || echo "0")
    if [ "${CHECKS_COUNT:-0}" -gt 0 ]; then
      break
    fi
    sleep 2
  done

  if [ "${CHECKS_COUNT:-0}" -gt 0 ]; then
    if ! gh pr checks "$PR_URL" --repo="$TARGET_REPO" --watch --interval 10; then
      echo "❌ Les checks CI ont échoué sur $PR_URL — fusion annulée."
      exit 1
    fi
  else
    echo "⚠️ Aucun check CI détecté sur $PR_URL ; poursuite du merge."
  fi

  echo "⚡ Fusion (merge) de la PR..."
  gh pr merge "$PR_URL" --repo="$TARGET_REPO" --merge --delete-branch
fi

echo "🔄 Synchronisation locale et mise à jour de github/$TARGET_BRANCH..."
git fetch gtm "$TARGET_BRANCH" --quiet
if [ "$(git rev-parse --abbrev-ref HEAD)" = "$TARGET_BRANCH" ]; then
  git merge --ff-only "gtm/$TARGET_BRANCH" --quiet
fi

if git remote | grep -q "^github$"; then
  if ! git push github "$TARGET_BRANCH" --quiet; then
    echo "⚠️ Avertissement : impossible de pousser '$TARGET_BRANCH' vers le remote 'github'. Synchronisez manuellement : git push github $TARGET_BRANCH"
  fi
fi

echo "🎉 Synchronisation réussie ! $PENDING_COUNT commit(s) intégrés à $TARGET_REPO/$TARGET_BRANCH."
