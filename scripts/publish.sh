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

# --- pre-flight: catch broken decks before they hit Vercel ---
echo "checking manifest ↔ slides/ consistency …"
node -e '
  const fs = require("fs");
  const m = JSON.parse(fs.readFileSync("manifest.json", "utf8"));
  const ids = new Set((m.decks || []).map(d => d.id));
  const dirs = fs.existsSync("slides")
    ? fs.readdirSync("slides", { withFileTypes: true }).filter(e => e.isDirectory()).map(e => e.name)
    : [];
  let ok = true;
  for (const d of m.decks || []) {
    if (!fs.existsSync(d.path)) { console.error(`✖ manifest entry "${d.id}" points to a missing file: ${d.path}`); ok = false; }
  }
  for (const id of dirs) {
    if (!ids.has(id)) { console.error(`✖ slides/${id} exists on disk but has no manifest.json entry (orphaned deck?)`); ok = false; }
  }
  process.exit(ok ? 0 : 1);
' || { echo "aborting publish — fix the above (see manifest.json / slides/), or remove the orphan with scripts/remove-slide.sh" >&2; exit 1; }

echo "checking deck asset paths …"
BAD=0
while IFS= read -r -d "" f; do
  if grep -qE '(\.\./){3,}assets/|cdn\.jsdelivr\.net/gh/lewislulu/html-ppt-skill' "$f"; then
    echo "✖ $f references an over-nested (../../../assets/) or un-vendored CDN asset path" >&2
    BAD=1
  fi
done < <(find slides -name "index.html" -print0 2>/dev/null)
if [[ "$BAD" -ne 0 ]]; then
  echo "aborting publish — re-run scripts/add-slide.sh on the offending deck, or fix its asset paths by hand to ../../assets/…" >&2
  exit 1
fi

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
