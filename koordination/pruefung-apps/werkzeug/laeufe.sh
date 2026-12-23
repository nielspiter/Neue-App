#!/bin/bash
# Stößt Bau- und Fotoläufe an, wiederholt nur Läufe, die keinen Mac bekamen. Höchstens 4 Versuche je Lauf.
R=repos/nielspiter/Neue-App; L=/tmp/claude-0/s/817574311366/scratchpad/laeufe.log
log(){ echo "$(date -u +%H:%M) $*" >> $L; }
warte(){ while :; do s=$(gh api $R/actions/runs/$1 --jq '.status+" "+(.conclusion//"")' 2>/dev/null); case "$s" in completed*) echo "${s#completed }"; return;; esac; sleep 60; done; }
ohne_mac(){ [ "$(gh api "$R/actions/runs/$1/jobs?per_page=60" --jq '[.jobs[]|select((.labels|join(",")|test("macos")) and .conclusion!="success" and .conclusion!="skipped" and (.runner_name//"")!="")]|length')" = 0 ]; }
lauf(){ # name, id
  for v in 1 2 3 4; do e=$(warte $2); [ "$e" = success ] && { log "$1 $2 grün"; return 0; }
    ohne_mac $2 || { log "$1 $2 $e – echter Fehler"; return 1; }
    log "$1 $2 $e – kein Mac, Versuch $v"; [ $v = 4 ] && return 2; gh api -X POST $R/actions/runs/$2/rerun-failed-jobs >/dev/null 2>&1 || gh api -X POST $R/actions/runs/$2/rerun >/dev/null 2>&1; sleep 30; done; }
fotos(){ a=$1; b=claude/pruef-${a,,}; gh api -X POST $R/actions/workflows/screenshots.yml/dispatches -f ref=$b -f "inputs[apps]=$a" -f 'inputs[teile]=1' && sleep 20
  id=$(gh api "$R/actions/runs?branch=$b&event=workflow_dispatch&per_page=1" --jq '.workflow_runs[0].id'); log "$a Fotos $id gestartet"; lauf "$a-Fotos" $id; }
app(){ if [ -n "$2" ]; then gh api -X POST $R/actions/runs/$2/rerun-failed-jobs >/dev/null 2>&1 || gh api -X POST $R/actions/runs/$2/rerun >/dev/null 2>&1; sleep 30; lauf "$1-Bau" $2 || return; fi; fotos $1; }
: > $L
app Startbahn 51155334531 & app Paketlotse 51154192547 & app Preiswacht "" & app Boerse "" & wait; log ENDE; cat $L
