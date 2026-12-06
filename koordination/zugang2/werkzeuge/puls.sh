#!/bin/bash
# Puls z2: höchstens alle 5 Min
S=/tmp/claude-0/s/583818703885/scratchpad; L=$S/.puls-last; now=$(date +%s)
[ -f $L ] && [ $((now-$(cat $L))) -lt 300 ] && { echo "Puls übersprungen (<5 Min)"; exit 0; }
cd /home/user/Neue-App && git fetch -q origin claude/puls-z2:refs/remotes/origin/claude/puls-z2 || exit 1
[ -d $S/puls ] || git worktree add -q --detach $S/puls origin/claude/puls-z2
cd $S/puls && git checkout -q --detach origin/claude/puls-z2 && date -u '+%Y-%m-%dT%H:%M:%SZ' > puls.txt && git add puls.txt && git commit -qm "Puls z2 [skip ci]" && git push -q origin HEAD:claude/puls-z2 && echo $now > $L && echo "Puls $(cat puls.txt)"
