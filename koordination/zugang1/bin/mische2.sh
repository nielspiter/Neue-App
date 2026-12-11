#!/bin/bash
# mische2.sh <PR> <Lauf-ID>: Lauf grün, Ergebnis nach Einmischen weicht vom Lauf-Stand in PR-eigenen Dateien höchstens bei Texten ab → einmischen.
n=$1; r=$2; A=repos/nielspiter/Neue-App
gh api $A/pulls/$n --jq .title | grep -qi "ZURÜCKHALTEN" && { echo "$n zurückgehalten"; exit 1; }
cd "${REPO_DIR:-$PWD}" || exit 1
base=$(gh api $A/pulls/$n --jq .base.ref); git fetch -q origin "$base"
ref=$(gh api $A/pulls/$n --jq .head.ref); git fetch -q origin "$ref"; h=$(git rev-parse FETCH_HEAD)
c=$(gh api $A/actions/runs/$r --jq .conclusion); rh=$(gh api $A/actions/runs/$r --jq .head_sha); git fetch -q origin "$(gh api $A/actions/runs/$r --jq .head_branch)"
res=$(git merge-tree --write-tree origin/$base $h) || { echo "$n Konflikt"; exit 1; }; res=$(echo "$res"|head -1)
bad=$(comm -12 <(git diff --name-only $rh $res|sort) <(git diff --name-only origin/$base...$h|sort) | grep -v 'Localizable.strings$')
echo "$n lauf=$c abweichend=[${bad}]"
[ "$c" = success ] && [ -z "$bad" ] || exit 1
for i in 1 2 3 4 5 6 7 8; do m=$(gh api $A/pulls/$n --jq .mergeable); [ "$m" = true ] || [ "$m" = false ] && break; sleep 6; done
[ "$m" = true ] || { echo "$n mergeable=$m"; exit 1; }
gh api -X PUT $A/pulls/$n/merge -f merge_method=squash -f commit_title="$(gh api $A/pulls/$n --jq .title) [skip ci] (#$n)" --jq '"eingemischt: \(.merged)"'
