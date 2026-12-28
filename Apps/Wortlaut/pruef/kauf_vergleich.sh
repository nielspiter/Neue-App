#!/bin/bash
# Nur auf dem Wegwerf-Prüfzweig. Sucht die Ursache von „Jahresabo wurde nicht geladen“: dieselbe Kauf-Prüfung mit je
# einer Änderung. Ändert nichts am Ergebnis des Prüflaufs. Aufruf aus Apps/Wortlaut nach dem normalen Testlauf.
set -uo pipefail
SIM=$(../../scripts/pick_simulator.sh)
DD="$RUNNER_TEMP/dd-Wortlaut"
OUT="$RUNNER_TEMP/kauf"; mkdir -p "$OUT"
APP="$DD/Build/Products/Debug-iphonesimulator/Wortlaut.app"
STORE="$APP/PlugIns/WortlautTests.xctest/Store.storekit"
ORIG=Config/Store.storekit
SUMMARY=()

xcodebuild -version; uname -m; xcrun simctl list devices | grep "$SIM"; xcrun simctl list runtimes | grep iOS
ls -la "$STORE" || exit 1
cmp "$STORE" "$ORIG" && echo "Test-Datei im Testpaket gleich der Vorlage"
codesign -dv "$APP" 2>&1 | head -5

# meldungen <name> <beginn>: was der Laden-Dienst des Simulators dazu sagt
meldungen() {
  xcrun simctl spawn "$SIM" log show --start "$2" --info --debug --style compact \
    --predicate 'process == "storekitd" OR subsystem CONTAINS[c] "storekit"' > "$OUT/$1-storekitd.log" 2>&1
  echo "storekitd: $(wc -l < "$OUT/$1-storekitd.log") Zeilen, davon wichtig:"
  grep -iE 'wortlaut|octane|test ?session|configuration|error|fail|parse|decod' "$OUT/$1-storekitd.log" | cut -c1-420 | head -n 45
}

# lauf <name> <weitere xcodebuild-Angaben>
lauf() {
  local name="$1"; shift
  local beginn; beginn=$(date '+%Y-%m-%d %H:%M:%S')
  echo "::group::$name"
  xcrun simctl uninstall "$SIM" com.nielspiter.wortlaut 2>/dev/null
  xcodebuild "$@" -project Wortlaut.xcodeproj -scheme Wortlaut -destination "id=$SIM" -derivedDataPath "$DD" \
    -only-testing:WortlautTests/StoreFlowTests -only-testing:WortlautTests/StoreProbeTests \
    -test-timeouts-enabled YES -maximum-test-execution-time-allowance 180 > "$OUT/$name.log" 2>&1
  local code=$?
  grep -E "KAUF-PROBE|StoreFlowTests:|error:|Test Case .*(passed|failed|skipped)|Test skipped|TEST (EXECUTE )?(FAILED|SUCCEEDED)" "$OUT/$name.log" | cut -c1-420 | head -n 60
  meldungen "$name" "$beginn"
  echo "::endgroup::"
  local preise; preise=$(grep -oE "testPricesAndTrialAreShown\]' (passed|failed)" "$OUT/$name.log" | head -1 | grep -oE "passed|failed")
  local kauf; kauf=$(grep -oE "testPurchaseRestoreAndExpiry\]' (passed|failed|skipped)" "$OUT/$name.log" | head -1 | grep -oE "passed|failed|skipped")
  SUMMARY+=("$name: Preise ${preise:-kein Ergebnis}, Kauf ${kauf:-kein Ergebnis}, Ende $code")
}

# datei <python-Zeile>: Test-Datei im gebauten Testpaket ändern (d = Inhalt, s = Abos)
datei() {
  python3 - "$ORIG" "$STORE" "$1" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
s = d["subscriptionGroups"][0]["subscriptions"]
exec(sys.argv[3])
json.dump(d, open(sys.argv[2], "w", encoding="utf-8"), indent=2, ensure_ascii=False)
PY
}
OHNE=(test-without-building CODE_SIGNING_ALLOWED=NO)

lauf 1-unveraendert "${OHNE[@]}"
datei 's[0]["introductoryOffer"]["subscriptionPeriod"] = "P2W"'
lauf 2-zwei-Wochen-gratis "${OHNE[@]}"
datei 's[1]["introductoryOffer"] = dict(s[0]["introductoryOffer"], internalID="6500000002")'
lauf 3-beide-mit-einer-Woche "${OHNE[@]}"
datei 's[0]["introductoryOffer"]["subscriptionPeriod"] = "P2W"; s[1]["introductoryOffer"] = dict(s[0]["introductoryOffer"], internalID="6500000002")'
lauf 4-beide-zwei-Wochen-wie-GainPlate "${OHNE[@]}"
cp "$ORIG" "$STORE"
lauf 5-unveraendert-Gegenprobe "${OHNE[@]}"
xcrun simctl shutdown "$SIM"; xcrun simctl erase "$SIM"; xcrun simctl boot "$SIM"; xcrun simctl bootstatus "$SIM" -b > /dev/null
lauf 6-frischer-Simulator "${OHNE[@]}"
# Lokal signiert („-“, ohne Konto und ohne Schlüssel)
lauf 7-lokal-signiert test CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=YES CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=

echo "===== Kauf-Vergleich ====="
printf '%s\n' "${SUMMARY[@]}"
