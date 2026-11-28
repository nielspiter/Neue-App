#!/bin/bash
# Qualitätsprüfung einer App im Simulator: hängt den automatischen Rundgang (qa/UIRundgang)
# nur für diesen Lauf als UI-Test-Ziel an die App an und sammelt Befunde + Bildschirmfotos.
# Aufruf: scripts/qa_run.sh <AppOrdner> <Ausgabeordner>
set -uo pipefail
APP=$1
mkdir -p "$2"; OUT=$(cd "$2" && pwd)
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT/Apps/$APP"

# StoreKit-Testdatei, damit die Bezahlseite Preise, Zeitraum und Testphase zeigt.
python3 "$ROOT/scripts/qa_storekit.py" . qa.storekit || true

# Zusatz-Beschreibung nur für die Prüfung (wird nicht ins Repo übernommen).
cat > qa.yml <<YML
include:
  - project.yml
targets:
  ${APP}Rundgang:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - path: ../../qa/UIRundgang
      - path: qa.storekit
        buildPhase: resources
    dependencies:
      - target: ${APP}
    settings:
      base:
        GENERATE_INFOPLIST_FILE: YES
        PRODUCT_BUNDLE_IDENTIFIER: com.nielspiter.qa.rundgang
schemes:
  ${APP}Rundgang:
    build:
      targets:
        ${APP}: all
        ${APP}Rundgang: [test]
    run:
      storeKitConfiguration: qa.storekit
    test:
      targets:
        - ${APP}Rundgang
YML
xcodegen generate --spec qa.yml >/dev/null || { echo "::error::xcodegen fehlgeschlagen ($APP)"; exit 1; }

SIM=$("$ROOT/scripts/pick_simulator.sh")
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 || true
xcrun simctl ui "$SIM" appearance light || true

rm -rf "$OUT/result.xcresult"
TEST_RUNNER_QA_OUT="$OUT" xcodebuild test -project "$APP.xcodeproj" -scheme "${APP}Rundgang" \
  -destination "id=$SIM" -resultBundlePath "$OUT/result.xcresult" \
  -derivedDataPath "${RUNNER_TEMP:-/tmp}/qa-$APP" \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$OUT/xcodebuild.log" | grep -E "QA-BEFUND|QA-KENNZAHL|Test Case|error:|\*\* TEST" || true
STATUS=${PIPESTATUS[0]}

# Kennzahl App-Größe (Simulator-Debug-Bau; der App-Store-Bau ist kleiner, dient als Trend).
APPDIR="${RUNNER_TEMP:-/tmp}/qa-$APP/Build/Products/Debug-iphonesimulator/$APP.app"
[ -d "$APPDIR" ] && du -sk "$APPDIR" | awk '{print $1}' > "$OUT/appsize_kb"
if [ ! -s "$OUT/kennzahlen.jsonl" ]; then
  grep -o 'QA-KENNZAHL {.*}' "$OUT/xcodebuild.log" | sed 's/^QA-KENNZAHL //' > "$OUT/kennzahlen.jsonl" || true
fi
# Befunde auch aus dem Protokoll retten, falls der Simulator nicht in den Ordner schreiben durfte.
if [ ! -s "$OUT/befunde.jsonl" ]; then
  grep -o 'QA-BEFUND {.*}' "$OUT/xcodebuild.log" | sed 's/^QA-BEFUND //' > "$OUT/befunde.jsonl" || true
fi
# Bildschirmfotos aus dem Ergebnis holen, falls keine direkt geschrieben wurden.
if ! ls "$OUT"/*.png >/dev/null 2>&1; then
  xcrun xcresulttool export attachments --path "$OUT/result.xcresult" --output-path "$OUT/attachments" >/dev/null 2>&1 || true
fi
echo "Rundgang $APP beendet (Status $STATUS), Befunde: $(wc -l < "$OUT/befunde.jsonl" 2>/dev/null || echo 0)"
echo "$STATUS" > "$OUT/status"
exit 0
