#!/bin/bash
# Testet Apps nacheinander im iPhone-Simulator auf dem Mac des Inhabers. Dort liegt es als Apps-Test/funktion-tests.sh.
# Aufruf: bash funktion-tests.sh liste.txt > ergebnis.log 2>&1   (je Zeile: App VOLLER_COMMIT). Nur im Ordner Apps-Test, ohne Apple-Anmeldung.
# SIM = Kennung des Simulators (xcrun simctl list devices).
W="${W:?Ordner Apps-Test angeben}"; SIM="${SIM:?Simulator angeben}"
cd "$W" || exit 1
while read -r APP SHA; do
  [ -n "$APP" ] || continue
  if [ "$(df -g "$W" | tail -1 | awk '{print $4}')" -lt 12 ]; then echo "STOPP: weniger als 12 GB frei"; exit 1; fi
  Z="$W/xcode-funktion/$APP"; rm -rf "${W:?}/xcode-funktion/${APP:?}"; mkdir -p "$Z"
  git --git-dir="$W/quelle.git" fetch -q origin "$SHA" || { echo "$APP FEHLER beim Holen"; continue; }
  git --git-dir="$W/quelle.git" archive "$SHA" "Apps/$APP" Packages scripts docs | tar -x -C "$Z" || { echo "$APP FEHLER beim Entpacken"; continue; }
  for Q in qa/StoreTests qa/ShotUITests; do git --git-dir="$W/quelle.git" archive "$SHA" "$Q" 2>/dev/null | tar -x -C "$Z" 2>/dev/null; done
  # Lichtprobe braucht zusätzlich qa/beispielfotos.
  L="$W/xcode-funktion/$APP.log"
  (cd "$Z/Apps/$APP" && "$W/werkzeug/xcodegen/bin/xcodegen" generate) > "$L" 2>&1 || { echo "$APP FEHLER beim Projekt"; continue; }
  if xcodebuild test -project "$Z/Apps/$APP/$APP.xcodeproj" -scheme "$APP" -destination "id=$SIM" -derivedDataPath "$W/bau-acht" CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= >> "$L" 2>&1 </dev/null; then R=GRUEN; else R=ROT; fi
  echo "$APP $SHA $R $(date +%H:%M:%S) | $(grep -E 'Executed [0-9]+ tests' "$L" | tail -1)"
  [ $R = ROT ] && grep -E 'error:|\*\* .* FAILED' "$L" | grep -vE 'CoreData:|nw_proxy|ProcessSuspension|hapi' | sort -u | head -15
done < "$1"
echo FERTIG
