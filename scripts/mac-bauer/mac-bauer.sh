#!/bin/bash
# Mac-Bauer: baut und testet unsere Zweige auf dem eigenen Mac und meldet das Ergebnis als Commit-Status „mac-bau“.
# Sicherheit: holt NUR aus https://github.com/nielspiter/Neue-App und NUR die Zweige aus ZWEIGE (feste Liste,
# nur claude/project-thread-…). Nichts kommt von außen herein (kein Runner, keine Forks, keine Pull Requests).
# Schlüssel: nur im Schlüsselbund (Dienst „neue-app-mac-bauer“), Rechte nur „Commit statuses: schreiben“ + „Contents: lesen“.
# Ohne Schlüssel wird nur gebaut und lokal protokolliert. Ein Durchlauf je Aufruf (launchd ruft jede Minute auf).
set -uo pipefail
export PATH="$HOME/Claude/bin/xcodegen/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
REPO="nielspiter/Neue-App"
URL="https://github.com/$REPO.git"
ZWEIGE="claude/project-thread-rszyxa claude/project-thread-hebc7k claude/project-thread-vw10q6"
BASIS="${MAC_BAUER_DIR:-$HOME/Claude/mac-bauer}"
WORK="$BASIS/work"; LOGS="$BASIS/logs"; ERLEDIGT="$BASIS/erledigt.txt"
mkdir -p "$LOGS"; touch "$ERLEDIGT"

# Nur ein Durchlauf gleichzeitig.
LOCK="$BASIS/lauf.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  # Verwaiste Sperre (älter als 90 Min) aufräumen.
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +90 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" || exit 0; else exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT

TOKEN=$(security find-generic-password -s neue-app-mac-bauer -a github -w 2>/dev/null || true)
XCODE=$(xcodebuild -version 2>/dev/null | head -1 | sed 's/Xcode //')

status() {  # $1 sha, $2 state (pending|success|failure|error), $3 Beschreibung (max. 140 Zeichen)
  [ -z "$TOKEN" ] && return 0
  local desc; desc=$(printf '%s' "$3" | tr '\n"\\' '   ' | cut -c1-140)
  curl -fsS -m 20 -X POST -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/statuses/$1" \
    -d "{\"state\":\"$2\",\"context\":\"mac-bau\",\"description\":\"$desc\"}" >/dev/null \
    || echo "Status für $1 konnte nicht gesetzt werden"
}

[ -d "$WORK/.git" ] || git clone -q --filter=blob:none "$URL" "$WORK" || exit 1
cd "$WORK" || exit 1
git remote set-url origin "$URL"   # niemals eine andere Quelle

for zweig in $ZWEIGE; do
  [[ "$zweig" =~ ^claude/project-thread-[a-z0-9]+$ ]] || continue
  sha=$(git ls-remote origin "refs/heads/$zweig" | cut -f1)
  [ -n "$sha" ] || continue
  grep -qx "$sha" "$ERLEDIGT" && continue
  git fetch -q origin "+refs/heads/$zweig:refs/remotes/origin/$zweig" || continue
  git checkout -q -f --detach "$sha" || continue
  git clean -qfdx -e '*.xcodeproj'
  log="$LOGS/$(date +%Y%m%d-%H%M%S)-${zweig##*-}-${sha:0:8}.log"
  start=$SECONDS
  status "$sha" pending "Mac baut (Xcode $XCODE)"
  apps=$(GITHUB_REF_NAME="$zweig" GITHUB_EVENT_NAME=push scripts/changed_apps.sh "" 2>>"$log" | python3 -c 'import json,sys; print(" ".join(json.load(sys.stdin)))' 2>>"$log")
  kern=$(git diff --name-only "origin/claude/project-thread-hebc7k...$sha" 2>/dev/null | grep -qE '^Packages/' && echo ja || true)
  ok=1; fehler=""
  # Bevorzugt das feste Gerät „iPhone 18 Pro“ (auf dem Mac angelegt), sonst irgendein iPhone-Simulator.
  SIM=$(xcrun simctl list devices available 2>/dev/null | grep -m1 "${MAC_BAUER_GERAET:-iPhone 18 Pro} (" | grep -oE '[0-9A-F]{8}-[0-9A-F-]{27}' || true)
  [ -n "$SIM" ] || SIM=$(scripts/pick_simulator.sh 2>>"$log") || { ok=0; fehler="Kein iPhone-Simulator auf dem Mac"; }
  if [ "$ok" = 1 ] && [ -n "$kern" ]; then
    ( cd Packages/PhotoCore && xcodebuild test -scheme PhotoCore-Package -destination "id=$SIM" -skipPackagePluginValidation ) >>"$log" 2>&1 \
      || { ok=0; fehler="Kern-Tests rot"; }
  fi
  for app in $apps; do
    [ "$ok" = 1 ] || break
    ( cd "Apps/$app" && xcodegen generate >/dev/null && xcodebuild test -project "$app.xcodeproj" -scheme "$app" \
        -destination "id=$SIM" -derivedDataPath "$BASIS/dd-$app" CODE_SIGNING_ALLOWED=NO ) >>"$log" 2>&1 \
      || { ok=0; fehler="$app rot: $(grep -m1 -E 'error:|Failing tests:|failed' "$log" | sed 's|.*/||')"; }
  done
  min=$(( (SECONDS - start + 59) / 60 ))
  if [ "$ok" = 1 ]; then
    status "$sha" success "Grün in $min Min: ${apps:-nichts zu bauen}${kern:+ + Kern} (Xcode $XCODE)"
  else
    status "$sha" failure "$fehler"
  fi
  echo "$sha" >> "$ERLEDIGT"
  echo "$(date '+%F %T') $zweig ${sha:0:8} ok=$ok ${min} Min $fehler" >> "$BASIS/verlauf.txt"
done
# Alte Protokolle nach 7 Tagen löschen.
find "$LOGS" -name '*.log' -mtime +7 -delete 2>/dev/null || true
