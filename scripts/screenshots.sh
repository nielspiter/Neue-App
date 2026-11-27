#!/bin/bash
# Baut eine App für den Simulator und macht Bildschirmfotos der wichtigsten Ansichten.
# Aufruf: scripts/screenshots.sh <AppOrdner> <BundleID> <Ausgabeordner>
set -euo pipefail
APP=$1; BUNDLE=$2; OUT=$(cd "$(dirname "$3")" && pwd)/$(basename "$3")
ROOT=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$OUT"
cd "$ROOT/Apps/$APP"
xcodegen generate >/dev/null
SIM=$("$ROOT/scripts/pick_simulator.sh")
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null
xcodebuild build -project "$APP.xcodeproj" -scheme "$APP" -destination "id=$SIM" \
  -derivedDataPath "$RUNNER_TEMP/dd-$APP" CODE_SIGNING_ALLOWED=NO -quiet
xcrun simctl install "$SIM" "$RUNNER_TEMP/dd-$APP/Build/Products/Debug-iphonesimulator/$APP.app"
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true

shot() {
  local name=$1; shift
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  xcrun simctl launch "$SIM" "$BUNDLE" -AppleLanguages "(de)" -AppleLocale de_DE "$@" >/dev/null
  sleep 7
  xcrun simctl io "$SIM" screenshot "$OUT/$APP-$name.png" >/dev/null
  echo "Foto: $APP-$name"
}

shot 1-fragebogen -shotStage 0
shot 2-plan -shotStage 1 -seedDemo YES
shot 3-start -shotStage 2 -seedDemo YES
shot 4-verlauf -shotStage 2 -seedDemo YES -startTab diary
shot 4-rezepte -shotStage 2 -seedDemo YES -startTab recipes
shot 5-fortschritt -shotStage 2 -seedDemo YES -startTab progress
shot 6-profil -shotStage 2 -seedDemo YES -startTab profile
shot 7-bezahlseite -shotStage 2 -seedDemo YES -showPaywall YES
xcrun simctl ui "$SIM" appearance dark
shot 8-start-dunkel -shotStage 2 -seedDemo YES -startTab today
shot 8-start-dunkel-home -shotStage 2 -seedDemo YES -startTab home
xcrun simctl ui "$SIM" appearance light
