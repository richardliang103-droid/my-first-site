#!/usr/bin/env bash
# add-slide.sh — copy a finished html-ppt deck into the hub and register it.
#
# Usage:
#   bash scripts/add-slide.sh <source> "<title>" ["description"] ["YYYY-MM-DD"]
#
#   <source>  a deck folder (containing index.html) OR a single .html file
#   <title>   shown on the hub homepage (required)
#   description / date are optional (date defaults to today)
#
# Example:
#   bash scripts/add-slide.sh ~/decks/q3-review "Q3 業務回顧" "第三季成果與下一步" 2026-09-30
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"

SRC="${1:-}"; TITLE="${2:-}"; DESC="${3:-}"; DATE="${4:-$(date +%F)}"
if [[ -z "$SRC" || -z "$TITLE" ]]; then
  echo "usage: add-slide.sh <source> \"<title>\" [\"description\"] [YYYY-MM-DD]" >&2; exit 1
fi

# resolve source dir + index file
if [[ -d "$SRC" ]]; then SRCDIR="$SRC"; SRCFILE="$SRC/index.html"
else SRCDIR="$(dirname "$SRC")"; SRCFILE="$SRC"; fi
[[ -f "$SRCFILE" ]] || { echo "error: no index.html found at $SRCFILE" >&2; exit 1; }

# id = <date>-<ascii-slug-of-source-name>
BASE="$(basename "${SRC%/}")"; BASE="${BASE%.html}"
SLUG="$(echo "$BASE" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
[[ -z "$SLUG" ]] && SLUG="deck"
ID="${DATE}-${SLUG}"
DEST="slides/$ID"

if [[ -e "$DEST" ]]; then echo "error: $DEST already exists (pick another date/name)" >&2; exit 1; fi
mkdir -p "$DEST"
trap 'rm -rf "$DEST"' ERR

# copy the deck html + any sibling resources (style.css, images) — not nested dirs
cp "$SRCFILE" "$DEST/index.html"
shopt -s nullglob
for f in "$SRCDIR"/*.css "$SRCDIR"/*.js "$SRCDIR"/*.png "$SRCDIR"/*.jpg "$SRCDIR"/*.jpeg "$SRCDIR"/*.gif "$SRCDIR"/*.svg "$SRCDIR"/*.webp; do
  bn="$(basename "$f")"; [[ "$bn" == "index.html" ]] && continue
  cp "$f" "$DEST/"
done
# warn about sibling subdirectories (e.g. images/) — these are silently skipped
for d in "$SRCDIR"/*/; do
  [[ -d "$d" ]] || continue
  echo "⚠ skipping subfolder $(basename "$d")/ — only top-level files are copied; move its contents up or copy it manually into $DEST/" >&2
done
shopt -u nullglob

# normalize asset paths to the hub's shared assets (repo-root /assets, two levels up),
# and vendor any leftover html-ppt-skill CDN references to the same local assets.
sed -E -i.bak \
  -e 's#(href|src|data-theme-base)="(\.\./)+assets/#\1="../../assets/#g' \
  -e 's#(href|src)="https://cdn\.jsdelivr\.net/gh/lewislulu/html-ppt-skill@[^"/]*/assets/#\1="../../assets/#g' \
  "$DEST/index.html"
rm -f "$DEST/index.html.bak"

# auto-detect theme from the deck
THEME="$(grep -oE 'data-theme="[^"]+"' "$DEST/index.html" | head -1 | sed -E 's/.*"([^"]+)".*/\1/' || true)"

# register in manifest.json
JSON="$(DEST="$DEST" ID="$ID" TITLE="$TITLE" DESC="$DESC" DATE="$DATE" THEME="$THEME" node -e '
  const e={id:process.env.ID,title:process.env.TITLE,date:process.env.DATE,
    description:process.env.DESC,path:process.env.DEST+"/index.html"};
  if(process.env.THEME) e.theme=process.env.THEME;
  process.stdout.write(JSON.stringify(e));')"
node "$ROOT/scripts/manifest-edit.mjs" add "$JSON"

echo ""
echo "✔ added \"$TITLE\"  →  $DEST/index.html"
echo "  next:  bash scripts/publish.sh \"add: $TITLE\""
