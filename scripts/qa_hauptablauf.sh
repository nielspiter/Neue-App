#!/bin/bash
# Hauptablauf einer App im Simulator mit echter KI-Auswertung über den lokalen Vermittler (Messlatte 3.2 Nr. 28/33).
# Hängt qa/UIAblauf nur für diesen Lauf als UI-Test-Ziel an. Aufruf: scripts/qa_hauptablauf.sh <App> <Ausgabe> <Foto1,Foto2,...>
set -uo pipefail
APP=$1
mkdir -p "$2"; OUT=$(cd "$2" && pwd)
FOTOS=$3
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT/Apps/$APP"

# App spricht mit dem Vermittler auf diesem Mac (IP-Adresse statt Name: dafür braucht iOS keine Ausnahme).
printf 'PROXY_BASE_URL = http:/$()/127.0.0.1:8787\nAPP_SHARED_SECRET = qa\n' > Config/Secrets.xcconfig

cat > qa-ablauf.yml <<YML
include:
  - project.yml
targets:
  ${APP}Ablauf:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - path: ../../qa/UIAblauf
    dependencies:
      - target: ${APP}
    settings:
      base:
        GENERATE_INFOPLIST_FILE: YES
        PRODUCT_BUNDLE_IDENTIFIER: com.nielspiter.qa.ablauf
schemes:
  ${APP}Ablauf:
    build:
      targets:
        ${APP}: all
        ${APP}Ablauf: [test]
    test:
      targets:
        - ${APP}Ablauf
YML
xcodegen generate --spec qa-ablauf.yml >/dev/null || { echo "::error::xcodegen fehlgeschlagen ($APP)"; exit 1; }

SIM=$("$ROOT/scripts/pick_simulator.sh")
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 || true
xcrun simctl ui "$SIM" appearance light || true

rm -rf "$OUT/result.xcresult"
TEST_RUNNER_QA_OUT="$OUT" TEST_RUNNER_QA_FOTOS="$FOTOS" xcodebuild test -project "$APP.xcodeproj" -scheme "${APP}Ablauf" \
  -destination "id=$SIM" -resultBundlePath "$OUT/result.xcresult" \
  -derivedDataPath "${RUNNER_TEMP:-/tmp}/qa-ablauf-$APP" \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$OUT/xcodebuild.log" | grep -E "Test Case|error:|\*\* TEST" || true
STATUS=${PIPESTATUS[0]}
if ! ls "$OUT"/*.png >/dev/null 2>&1; then
  xcrun xcresulttool export attachments --path "$OUT/result.xcresult" --output-path "$OUT/attachments" >/dev/null 2>&1 || true
fi
rm -f Config/Secrets.xcconfig
echo "$STATUS" > "$OUT/status"
echo "Hauptablauf $APP beendet (Status $STATUS)"
exit 0
