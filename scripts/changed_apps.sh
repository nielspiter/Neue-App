#!/usr/bin/env bash
# Welche Apps muss die CI bauen? Gibt eine JSON-Liste der Ordnernamen unter Apps/ aus.
# Alle Apps: auf dem Basis-Zweig, bei Änderungen am Kern oder an Bau-Skripten, oder wenn
# kein Vergleichsstand gefunden wird. Sonst nur die Apps, deren Ordner sich geändert hat.
# Aufruf: scripts/changed_apps.sh <vorheriger-commit oder leer>
set -euo pipefail
BEFORE="${1:-}"
BASE_BRANCH="claude/project-thread-t4magn"
all() { ls Apps/*/project.yml 2>/dev/null | cut -d/ -f2 | jq -R . | jq -cs .; exit 0; }

[ "${GITHUB_REF_NAME:-}" = "$BASE_BRANCH" ] && all
[ "${GITHUB_EVENT_NAME:-push}" = "workflow_dispatch" ] && all

SAMMEL="claude/project-thread-hebc7k"
base=""
if [ "${GITHUB_REF_NAME:-}" = "$SAMMEL" ]; then
  # Sammelzweig: nur was dieser Push neu bringt (meist eine eingemischte App).
  if [ -n "$BEFORE" ] && ! [[ "$BEFORE" =~ ^0+$ ]] && git cat-file -e "$BEFORE^{commit}" 2>/dev/null; then base="$BEFORE"; fi
else
  # App-Zweig: alles, was der Zweig gegenüber dem Sammelzweig (sonst dem Basis-Zweig) ändert.
  # So baut ein Einmischen des Sammelzweigs nicht alle Apps neu, sondern nur die eigene.
  for ref in "$SAMMEL" "$BASE_BRANCH"; do
    if git fetch -q origin "$ref" 2>/dev/null; then base=$(git merge-base HEAD FETCH_HEAD || true); [ -n "$base" ] && break; fi
  done
fi
[ -z "$base" ] && all

# Reine Text-Dateien (SOLL.md, APP.md, Berichte) bauen nichts neu. Änderungen an Abläufen oder am
# Foto-Skript bauen nicht alle 30 Apps (das würde die Mac-Server für Stunden belegen).
files=$(git diff --name-only "$base" HEAD | grep -vE '\.md$' || true)
if echo "$files" | grep -qE '^(Packages/|scripts/(pick_simulator|make_icon)\.sh)'; then all; fi
# Ohne geänderte App eine leere Liste ausgeben (kein Fehler).
{ echo "$files" | grep -E '^Apps/[^/]+/' || true; } | cut -d/ -f2 | sort -u \
  | while read -r app; do if [ -n "$app" ] && [ -f "Apps/$app/project.yml" ]; then echo "$app"; fi; done \
  | jq -R . | jq -cs .
