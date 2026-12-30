#!/bin/bash
# Prüft die E-Rechnungen der App gegen das amtliche Regelwerk der KoSIT (Schema CII D16B, EN 16931, XRechnung 3.0.2).
# Läuft als Bauschritt vor den Tests (project.yml, Ziel HandfestTests), also in jeder CI und an jedem Mac.
# Endet mit einem Fehler (Lauf wird rot), sobald eine Datei nicht besteht. Läuft auch unter Linux:
#   SWIFTC=<Pfad zu swiftc> bash Apps/Handfest/qa/e-rechnung-pruefen.sh [Arbeitsordner]
set -euo pipefail
APP="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-${DERIVED_FILE_DIR:-$(mktemp -d)}}/e-rechnung"
RULES="$APP/qa/regelwerk"
OUT="$WORK/xml"
rm -rf "$OUT" "$WORK/berichte"
[ -z "${UNLOCALIZED_RESOURCES_FOLDER_PATH:-}" ] || rm -f "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/e-rechnung-pruefung.txt"
mkdir -p "$OUT" "$WORK/berichte"

fail() { echo "error: E-Rechnung: $*" >&2; exit 1; }

# 1. Beispiele mit dem echten Rechnungs-Code der App erzeugen (ohne Simulator).
SRC=("$APP"/Sources/Billing/{AppCalendar,Billing,SkontoPayment,Input,SiteMeasurement,BillingStore,XRechnung,SharedFiles,SentArchive}.swift "$APP/Tests/EInvoiceCases.swift" "$APP/qa/Erzeuger.swift")
FLAGS=(-swift-version 5 -D EINVOICE_GENERATOR -parse-as-library -o "$WORK/erzeuger")
if [ "$(uname)" = Darwin ]; then
  # Eigene, leere Umgebung: Xcode setzt im Bauschritt iPhone-Einstellungen (SDKROOT …), hier entsteht ein Mac-Programm.
  env -i PATH=/usr/bin:/bin:/usr/sbin HOME="$HOME" TMPDIR="${TMPDIR:-/tmp}" DEVELOPER_DIR="${DEVELOPER_DIR:-$(xcode-select -p)}" \
    xcrun --sdk macosx swiftc -target "$(uname -m)-apple-macos14.0" "${FLAGS[@]}" "${SRC[@]}" || fail "Erzeuger lässt sich nicht bauen"
else
  "${SWIFTC:-swiftc}" "${FLAGS[@]}" "${SRC[@]}" || fail "Erzeuger lässt sich nicht bauen"
fi
COUNT=$(env -i HOME="$HOME" TMPDIR="${TMPDIR:-/tmp}" "$WORK/erzeuger" "$OUT" "$APP/Resources/de.lproj/Localizable.strings") \
  || fail "Beispiele lassen sich nicht erzeugen"
[ "$COUNT" -ge 23 ] || fail "nur $COUNT Beispiele erzeugt"

# 2. Prüfprogramm Saxon (liegt bei, siehe regelwerk/QUELLEN.md; kein Netz nötig).
JAVA=java
shopt -s nullglob
for home in "${JAVA_HOME_21_arm64:-}" "${JAVA_HOME_17_arm64:-}" "${JAVA_HOME_21_X64:-}" "${JAVA_HOME:-}" \
  /Library/Java/JavaVirtualMachines/*/Contents/Home "$HOME"/hostedtoolcache/Java_*/*/*/Contents/Home; do
  [ -n "$home" ] && [ -x "$home/bin/java" ] && { JAVA="$home/bin/java"; break; }
done
if ! "$JAVA" -version >/dev/null 2>&1; then
  # Auf GitHub ist fehlendes Java immer ein Fehler. Nur an einem privaten Mac läuft der Rest der Tests weiter;
  # `ZZXRechnungExportTests` meldet die Prüfung dann als übersprungen, nie als bestanden.
  { [ -z "${CI:-}${GITHUB_ACTIONS:-}" ] && [ "$(id -un)" != runner ] && [ -n "${UNLOCALIZED_RESOURCES_FOLDER_PATH:-}" ]; } || fail "Java fehlt"
  echo "warning: E-Rechnung: Java fehlt, amtliche Prüfung NICHT gelaufen"
  mkdir -p "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
  echo "JAVA FEHLT" > "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/e-rechnung-pruefung.txt"
  exit 0
fi
CP="$RULES/saxon/Saxon-HE-12.5.jar:$RULES/saxon/xmlresolver-5.2.2.jar"

# 3. Gegenprobe: dieselbe Datei ohne die E-Mail des Kunden, § 13b ohne seine USt-IdNr., mit falscher Summe und mit falschem Element MUSS durchfallen.
#    So fällt auf, wenn die Prüfung selbst nichts mehr findet.
mkdir -p "$WORK/gegenprobe"; rm -f "$WORK/gegenprobe"/*
awk '/<ram:BuyerTradeParty>/{b=1} /<\/ram:BuyerTradeParty>/{b=0} b&&/<ram:URIUniversalCommunication>/{s=1} !s{print} /<\/ram:URIUniversalCommunication>/{s=0}' \
  "$OUT/standard.xml" > "$WORK/gegenprobe/ohne-kunden-email.xml"
awk '/<ram:BuyerTradeParty>/{b=1} /<\/ram:BuyerTradeParty>/{b=0} b&&/<ram:SpecifiedTaxRegistration>/{s=1} !s{print} /<\/ram:SpecifiedTaxRegistration>/{s=0}' \
  "$OUT/par13b.xml" > "$WORK/gegenprobe/par13b-ohne-kunden-ustid.xml"
sed 's#<ram:DuePayableAmount>.*</ram:DuePayableAmount>#<ram:DuePayableAmount>1.00</ram:DuePayableAmount>#' "$OUT/standard.xml" > "$WORK/gegenprobe/falsche-summe.xml"
sed 's#ram:CityName#ram:Stadt#g' "$OUT/standard.xml" > "$WORK/gegenprobe/falsches-element.xml"

check() { # Datei -> 0 gültig; Meldungen nach stdout
  local name; name="$(basename "$1" .xml)"; local bad=0 rules report
  if ! xmllint --noout --nonet --schema "$RULES/xsd/CrossIndustryInvoice_100pD16B.xsd" "$1" 2> "$WORK/berichte/$name-schema.txt"; then
    grep -m3 "error" "$WORK/berichte/$name-schema.txt" || true; bad=1
  fi
  for rules in EN16931 XRechnung; do
    report="$WORK/berichte/$name-$rules.xml"
    "$JAVA" -cp "$CP" net.sf.saxon.Transform -s:"$1" -xsl:"$RULES/$rules-CII-validation.xsl" -o:"$report" 2> "$WORK/berichte/$name-$rules.log" \
      || { cat "$WORK/berichte/$name-$rules.log"; return 2; }
    # Ohne geprüfte Regeln ist der Bericht nichts wert.
    grep -q "fired-rule" "$report" || { echo "keine Regel ausgeführt ($rules)"; return 2; }
    python3 -I - "$report" <<'PY' || bad=1
import sys, xml.etree.ElementTree as E
ns = "{http://purl.oclc.org/dsdl/svrl}"
found = [a for tag in ("failed-assert", "successful-report") for a in E.parse(sys.argv[1]).iter(ns + tag)]
for a in found:
    print("  ", a.get("flag"), a.get("id"), " ".join("".join(a.itertext()).split())[:200])
sys.exit(1 if any(a.get("flag") not in ("warning", "information", "info") for a in found) else 0)
PY
  done
  return $bad
}

for file in "$WORK"/gegenprobe/*.xml; do
  status=0; text="$(check "$file")" || status=$?
  [ "$status" = 1 ] || fail "Gegenprobe $(basename "$file") wurde nicht beanstandet: Die Prüfung greift nicht. $text"
  echo "Gegenprobe $(basename "$file" .xml): zu Recht abgelehnt ($(echo "$text" | grep -oE 'PEPPOL-[A-Z0-9-]+|BR-[A-Z0-9-]+|Stadt' | sort -u | tr '\n' ' '))"
done

BAD=0
for file in "$OUT"/*.xml; do
  status=0; text="$(check "$file")" || status=$?
  if [ "$status" = 0 ]; then echo "E-Rechnung $(basename "$file" .xml): gültig"; [ -z "$text" ] || echo "$text"
  else echo "error: E-Rechnung $(basename "$file" .xml): UNGÜLTIG"; echo "$text"; BAD=1; fi
done
[ "$BAD" = 0 ] || exit 1
# Grenzfälle, die die Prüfliste der App gar nicht erst herauslässt.
cat "$WORK/gesperrt.txt"
DONE="E-Rechnung: $COUNT Beispiele und $(ls "$OUT"/grenzfall-*.xml | wc -l | tr -d ' ') Grenzfälle gültig, $(grep -c gesperrt "$WORK/gesperrt.txt") Grenzfälle von der Prüfliste gesperrt; geprüft nach Schema CII D16B, EN 16931 (CEN 1.3.16) und XRechnung 3.0.2"
echo "$DONE"
# Beleg ins Testpaket legen: `ZZXRechnungExportTests` verlangt ihn und schreibt ihn ins Protokoll.
if [ -n "${UNLOCALIZED_RESOURCES_FOLDER_PATH:-}" ]; then
  mkdir -p "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
  { ls "$OUT" | sed 's/\.xml$/ gültig/'; cat "$WORK/gesperrt.txt"; echo "$DONE"; } > "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/e-rechnung-pruefung.txt"
fi
