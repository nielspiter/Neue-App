#!/bin/bash
# Hauptablauf einer App im Simulator mit echter KI-Auswertung über den lokalen Vermittler (Messlatte 3.2 Nr. 28/33).
# Hängt qa/UIAblauf nur für diesen Lauf als UI-Test-Ziel an. Aufruf: scripts/qa_hauptablauf.sh <App> <Ausgabe> <Foto1,Foto2,...>
set -uo pipefail
APP=$1
mkdir -p "$2"; OUT=$(cd "$2" && pwd)
FOTOS=$3
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT/Apps/$APP"

# App spricht mit dem Vermittler auf diesem Mac. Sie nimmt nur https an: eigenes Test-Zertifikat (nur für diesen Lauf),
# dessen Stammzertifikat dem Simulator als vertrauenswürdig gegeben wird.
TLS="${RUNNER_TEMP:-/tmp}/qa-tls"; mkdir -p "$TLS"
openssl() { local o=/opt/homebrew/opt/openssl@3/bin/openssl; [ -x "$o" ] || o=/usr/local/opt/openssl@3/bin/openssl; [ -x "$o" ] || o=$(type -P openssl); "$o" "$@"; }
openssl req -x509 -newkey rsa:2048 -nodes -keyout "$TLS/ca.key" -out "$TLS/ca.pem" -days 3 -subj "/CN=QA Test CA" \
  -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" 2>/dev/null
openssl req -newkey rsa:2048 -nodes -keyout "$TLS/key.pem" -out "$TLS/req.csr" -subj "/CN=127.0.0.1" 2>/dev/null
printf 'subjectAltName=IP:127.0.0.1\nextendedKeyUsage=serverAuth\nbasicConstraints=CA:FALSE\nkeyUsage=digitalSignature,keyEncipherment\n' > "$TLS/ext.cnf"
openssl x509 -req -in "$TLS/req.csr" -CA "$TLS/ca.pem" -CAkey "$TLS/ca.key" -CAcreateserial -out "$TLS/cert.pem" -days 3 -sha256 -extfile "$TLS/ext.cnf" 2>/dev/null
cat "$TLS/cert.pem" "$TLS/ca.pem" > "$TLS/chain.pem"
nohup node "$ROOT/qa/UIAblauf/tls_vorschalt.mjs" "$TLS/chain.pem" "$TLS/key.pem" > "$OUT/vorschalt.log" 2>&1 &
sleep 2
curl -fsS --cacert "$TLS/ca.pem" https://127.0.0.1:8443/health >/dev/null && echo "HTTPS-Vorschaltung bereit" || { echo "::error::HTTPS-Vorschaltung antwortet nicht"; cat "$OUT/vorschalt.log"; }
printf 'PROXY_BASE_URL = https:/$()/127.0.0.1:8443\nAPP_SHARED_SECRET = qa\n' > Config/Secrets.xcconfig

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
xcrun simctl keychain "$SIM" add-root-cert "$TLS/ca.pem" || echo "::warning::Stammzertifikat nicht im Simulator"
xcrun simctl uninstall "$SIM" "$(grep -m1 -E '^\s*PRODUCT_BUNDLE_IDENTIFIER:' project.yml | awk '{print $2}')" 2>/dev/null || true
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 || true
xcrun simctl ui "$SIM" appearance light || true

rm -rf "$OUT/result.xcresult"
TEST_RUNNER_QA_OUT="$OUT" TEST_RUNNER_QA_FOTOS="$FOTOS" TEST_RUNNER_QA_KNOEPFE="${QA_KNOEPFE:-}" TEST_RUNNER_QA_ZIEL="${QA_ZIEL:-}" xcodebuild test -project "$APP.xcodeproj" -scheme "${APP}Ablauf" \
  -destination "id=$SIM" -resultBundlePath "$OUT/result.xcresult" \
  -derivedDataPath "${RUNNER_TEMP:-/tmp}/qa-ablauf-$APP" \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$OUT/xcodebuild.log" | grep -E "Test Case|error:|\*\* TEST" || true
STATUS=${PIPESTATUS[0]}
if ! ls "$OUT"/*.png >/dev/null 2>&1; then
  xcrun xcresulttool export attachments --path "$OUT/result.xcresult" --output-path "$OUT/attachments" >/dev/null 2>&1 || true
fi
rm -f Config/Secrets.xcconfig
echo "$STATUS" > "$OUT/status"
echo "Anfragen an den Vermittler:"; cat "$OUT/vorschalt.log"
echo "Hauptablauf $APP beendet (Status $STATUS)"
exit 0
