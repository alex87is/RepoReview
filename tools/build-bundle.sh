#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="${1:-$(date +%F)}"
BUNDLE="dist/reporeview-bundle-${STAMP}.zip"

cd "$ROOT"
mkdir -p dist

rm -f "$BUNDLE"

items=(
  "index.html"
  "by-date.html"
  "reviews.html"
  "repo-day-view"
  "repo-prs"
  "repo-reviews"
  "resources"
  "theme.html"
  "README.md"
  "CLAUDE.md"
)

existing=()
for item in "${items[@]}"; do
  if [[ -e "$item" ]]; then
    existing+=("$item")
  fi
done

if [[ ${#existing[@]} -eq 0 ]]; then
  echo "No bundle inputs found." >&2
  exit 1
fi

zip -qr "$BUNDLE" "${existing[@]}"
echo "$BUNDLE"
