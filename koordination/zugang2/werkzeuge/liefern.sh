#!/bin/bash
# liefern.sh <worktree> <branch> <base> <pr-title> <pr-bodyfile> <commitmsg> <files...>
set -e
WT=$1; BR=$2; BASE=$3; TITLE=$4; BODY=$5; MSG=$6; shift 6
cd "$WT"
if [ "$#" -gt 0 ]; then git add "$@"; fi
if ! git diff --cached --quiet; then
git commit -qm "$MSG

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017o49zEgUVfMvhGFpnWq2Cd"; fi
for i in 1 2 3 4; do git push -q -u origin "$BR" 2>&1 | grep -v '^remote' && break || sleep $((i*2)); done
gh api repos/nielspiter/Neue-App/pulls -f title="$TITLE" -f head="$BR" -f base="$BASE" -F body=@"$BODY" --jq .html_url
