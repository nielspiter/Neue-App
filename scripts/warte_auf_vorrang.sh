#!/bin/bash
# Vorrang für GainPlate: Bevor ein Mac-Job einer anderen App startet, warten, bis auf dem GainPlate-Zweig
# kein Lauf mehr wartet oder läuft (GitHub kennt keine Priorität; so belegt Wiederwert keine Mac-Plätze,
# die GainPlate braucht). Wartet höchstens VORRANG_MAX_MIN Minuten (Standard 180), dann geht es trotzdem weiter.
# Braucht GH_TOKEN (github.token reicht) und GITHUB_REPOSITORY.
set -uo pipefail
ZWEIG="${VORRANG_ZWEIG:-claude/project-thread-rszyxa}"
MAX="${VORRANG_MAX_MIN:-180}"
start=$SECONDS
while :; do
  n=0
  for st in queued in_progress waiting pending requested; do
    c=$(gh api "repos/$GITHUB_REPOSITORY/actions/runs?branch=$ZWEIG&status=$st&per_page=1" --jq .total_count 2>/dev/null || echo 0)
    n=$((n + c))
  done
  [ "$n" -eq 0 ] && { echo "Kein GainPlate-Lauf aktiv, es geht los."; exit 0; }
  [ $(( (SECONDS - start) / 60 )) -ge "$MAX" ] && { echo "::warning::Nach $MAX Min noch $n GainPlate-Läufe aktiv, starte trotzdem."; exit 0; }
  echo "$n GainPlate-Lauf/Läufe aktiv, warte 60 s …"
  sleep 60
done
