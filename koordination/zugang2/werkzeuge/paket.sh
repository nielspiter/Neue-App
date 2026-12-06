#!/bin/bash
# paket.sh <nr> <ergebnis-text> <takt-modell> ; aktualisiert Paketdatei in in-arbeit, Takt, Lebenszeichen; push cznay1
set -e
N=$1; ERG=$2; MOD=$3
cd /tmp/claude-0/s/583818703885/scratchpad/wt
git stash -u -q 2>/dev/null || true
git fetch -q origin claude/project-thread-cznay1 && git rebase -q FETCH_HEAD 2>/dev/null || git reset -q --hard FETCH_HEAD
git stash pop -q 2>/dev/null || true
F=koordination/aufgaben/in-arbeit/A-2026-12-05-$N.md
T=$(date -u '+%Y-%m-%d %H:%M')
python3 - "$F" "$ERG" <<'PY'
import sys
p,e=sys.argv[1],sys.argv[2]
s=open(p).read()
lines=s.split('\n')
for i,l in enumerate(lines):
    if l.startswith('| Ergebnis |'):
        lines[i]='| Ergebnis | '+e.replace('\n',' ')+' |'
s='\n'.join(lines)
s=s.replace('| Bearbeiter und Prüfer | Bearbeiter: Zugang 2','| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Bearbeiter: Zugang 2',1)
open(p,'w').write(s)
PY
echo "$T | A-2026-12-05-$N | $MOD | ja | " >> docs/abstimmung/zugang2-takt.md
echo "$T UTC | A-2026-12-05-$N geliefert | nicht ablesbar" >> koordination/lebenszeichen/zugang-2.md
git add $F docs/abstimmung/zugang2-takt.md koordination/lebenszeichen/zugang-2.md
git commit -qm "A-2026-12-05-$N geliefert (Zugang 2) [skip ci]

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017o49zEgUVfMvhGFpnWq2Cd"
for i in 1 2 3; do git push -q origin HEAD:claude/project-thread-cznay1 && echo pushed && break; git fetch -q origin claude/project-thread-cznay1; git rebase -q FETCH_HEAD; done
