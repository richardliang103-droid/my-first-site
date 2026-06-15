#!/usr/bin/env bash
# publish.sh — commit everything and push to GitHub (Vercel auto-deploys).
#
# Usage:
#   bash scripts/publish.sh ["commit message"]
#
# NOTE: run this on your Mac, where git has your GitHub credentials.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"

MSG="${1:-update slide hub}"

git add -A
if git diff --cached --quiet; then
  echo "nothing new to commit — will push any unpushed commits."
else
  git commit -m "$MSG"
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
echo "pushing to origin/$BRANCH …"
git push origin "$BRANCH"

echo ""
echo "✔ pushed. Vercel will redeploy automatically in ~30s."
