#!/usr/bin/env bash
# Welche Apps muss die CI bauen? Gibt eine JSON-Liste der Ordnernamen unter Apps/ aus.
# Alle Apps: auf dem Basis-Zweig, bei Änderungen am Kern, an Skripten oder Abläufen, oder wenn
# kein Vergleichsstand gefunden wird. Sonst nur die Apps, deren Ordner sich geändert hat.
# Aufruf: scripts/changed_apps.sh <vorheriger-commit oder leer>
set -euo pipefail
BEFORE="${1:-}"
BASE_BRANCH="claude/project-thread-t4magn"
all() { ls Apps/*/project.yml 2>/dev/null | cut -d/ -f2 | jq -R . | jq -cs .; exit 0; }

[ "${GITHUB_REF_NAME:-}" = "$BASE_BRANCH" ] && all
[ "${GITHUB_EVENT_NAME:-push}" = "workflow_dispatch" ] && all

base=""
if [ -n "$BEFORE" ] && ! [[ "$BEFORE" =~ ^0+$ ]] && git cat-file -e "$BEFORE^{commit}" 2>/dev/null; then
  base="$BEFORE"
elif git fetch -q origin "$BASE_BRANCH" 2>/dev/null; then
  base=$(git merge-base HEAD FETCH_HEAD || true)
fi
[ -z "$base" ] && all

files=$(git diff --name-only "$base" HEAD)
if echo "$files" | grep -qE '^(Packages/|scripts/|\.github/workflows/(ci|screenshots)\.yml)'; then all; fi
# Ohne geänderte App eine leere Liste ausgeben (kein Fehler).
{ echo "$files" | grep -E '^Apps/[^/]+/' || true; } | cut -d/ -f2 | sort -u \
  | while read -r app; do if [ -n "$app" ] && [ -f "Apps/$app/project.yml" ]; then echo "$app"; fi; done \
  | jq -R . | jq -cs .
