#!/usr/bin/env bash
# Welche Apps muss die CI bauen? Gibt eine JSON-Liste der Ordnernamen unter Apps/ aus.
# Alle Apps: auf dem Basis-Zweig, bei Änderungen am Kern oder an Bau-Skripten, oder wenn
# kein Vergleichsstand gefunden wird. Sonst nur die Apps, deren Ordner sich geändert hat.
# Aufruf: scripts/changed_apps.sh <vorheriger-commit oder leer>
set -euo pipefail
BEFORE="${1:-}"
BASE_BRANCH="claude/project-thread-t4magn"
KERN_BRANCH="claude/project-thread-vw10q6"
# Reihenfolge des Inhabers: diese Apps kommen in jedem Lauf zuerst auf die Mac-Rechner.
PRIORITY="Wiederwert Rotstift GainPlate"
ordered() {  # liest App-Namen zeilenweise, gibt sie als JSON-Liste aus, Vorrang-Apps zuerst
  local list; list=$(cat)
  # Pause des Inhabers: steht in scripts/aktive_apps.txt mindestens ein App-Name, werden nur diese Apps gebaut,
  # auch bei Kern-Änderungen. Datei leeren oder löschen hebt die Pause auf. ALLE_APPS=1 übergeht den Filter
  # (damit die CI weiter erkennt, ob der Kern betroffen ist).
  local active="scripts/aktive_apps.txt"
  if [ -z "${ALLE_APPS:-}" ] && [ -f "$active" ] && grep -qvE '^\s*(#|$)' "$active"; then
    list=$(echo "$list" | { grep -xFf <(grep -vE '^\s*(#|$)' "$active") || true; })
  fi
  { for p in $PRIORITY; do echo "$list" | grep -x "$p" || true; done
    echo "$list" | grep -vxE "$(echo "$PRIORITY" | tr ' ' '|')" || true; } | { grep -v '^$' || true; } | jq -R . | jq -cs .
}
all() { ls Apps/*/project.yml 2>/dev/null | cut -d/ -f2 | ordered; exit 0; }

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
own=$({ echo "$files" | grep -E '^Apps/[^/]+/' || true; } | cut -d/ -f2 | sort -u \
  | while read -r app; do if [ -n "$app" ] && [ -f "Apps/$app/project.yml" ]; then echo "$app"; fi; done)
if echo "$files" | grep -qE '^(Packages/|scripts/(pick_simulator|make_icon)\.sh)'; then
  # Kern geändert: alle Apps nur auf dem Sammelzweig und dem Kern-Zweig. Ein App-Zweig, der einen neueren
  # Kern eingemischt hat, baut nur seine eigenen Apps (sonst warten sie hinter 27 fremden Apps);
  # die übrigen Apps prüft der Kern-Zweig und der Sammelzweig.
  case "${GITHUB_REF_NAME:-}" in "$SAMMEL"|"$KERN_BRANCH") all ;; esac
  [ -z "$own" ] && all
fi
# Ohne geänderte App eine leere Liste ausgeben (kein Fehler).
echo "$own" | ordered
