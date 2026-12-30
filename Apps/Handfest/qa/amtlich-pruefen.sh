#!/bin/bash
# Prüft E-Rechnungen mit dem amtlichen Prüfprogramm der KoSIT (Validator 1.6.3, Konfiguration XRechnung v2026-08-31).
# Ergänzt `e-rechnung-pruefen.sh` (dieselben Regeln über Saxon, läuft vor jedem Test); hier entscheidet das Programm selbst.
# Aufruf:  bash Apps/Handfest/qa/amtlich-pruefen.sh <Ordner mit XML> [Arbeitsordner]
# Die XML-Dateien kommen aus dem echten Swift-Code, entweder
#   a) vom Erzeuger (`e-rechnung-pruefen.sh <Arbeitsordner>` legt sie unter <Arbeitsordner>/e-rechnung/xml ab) oder
#   b) aus den Testanhängen: xcrun xcresulttool export attachments --path <Lauf.xcresult> --output-path <Ordner>
# Braucht einmalig Netz (Maven Central, github.com), dazu java, mvn, git, python3.
set -euo pipefail
QA="$(cd "$(dirname "$0")" && pwd)"
[ -d "${1:-}" ] || { echo "Aufruf: $0 <Ordner mit XML> [Arbeitsordner]" >&2; exit 2; }
IN="$(cd "$1" && pwd)"
WORK="${2:-$(mktemp -d)}"
mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"
C="$WORK/konfiguration"; SRC="$WORK/kosit-quelle"
rm -rf "$C" "$WORK/berichte" "$WORK/gegenprobe" "$SRC"
mkdir -p "$C/resources/cii/16b/xsd" "$C/resources/cii/16b/xsl" "$C/resources/xrechnung/3.0.2/xsl" "$WORK/berichte" "$WORK/gegenprobe" "$WORK/programm"

# 1. Prüfprogramm (org.kosit:validator) mit dem, was es zum Start braucht.
dep() { echo "<dependency><groupId>$1</groupId><artifactId>$2</artifactId><version>$3</version></dependency>"; }
{ echo '<project xmlns="http://maven.apache.org/POM/4.0.0"><modelVersion>4.0.0</modelVersion><groupId>qa</groupId><artifactId>pruefer</artifactId><version>1</version><dependencies>'
  dep org.kosit validator 1.6.3; dep info.picocli picocli 4.7.7; dep org.glassfish.jaxb jaxb-runtime 4.0.5
  dep org.slf4j slf4j-simple 2.0.18; dep org.fusesource.jansi jansi 2.4.3
  echo '</dependencies></project>'; } > "$WORK/programm/pom.xml"
(cd "$WORK/programm" && mvn -q -B dependency:copy-dependencies -DoutputDirectory=lib)

# 2. Konfiguration: Szenario und Berichtsvorlagen aus der amtlichen Quelle (fester Stand), Regeln und Schema aus `regelwerk`
#    (aus derselben Fassung, siehe regelwerk/QUELLEN.md).
git clone -q --depth 1 --branch v2026-08-31 https://github.com/itplr-kosit/validator-configuration-xrechnung "$SRC"
cp "$QA"/regelwerk/xsd/* "$C/resources/cii/16b/xsd/"
cp "$QA/regelwerk/EN16931-CII-validation.xsl" "$C/resources/cii/16b/xsl/"
cp "$QA/regelwerk/XRechnung-CII-validation.xsl" "$C/resources/xrechnung/3.0.2/xsl/"
cp "$SRC/src/default-report.xsl" "$SRC/src/xrechnung-report.xsl" "$C/resources/"
python3 -I - "$SRC/scenarios.xml" "$C/scenarios.xml" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
# Nur das Szenario, das die App erzeugt (XRechnung, Syntax CII), samt Kopf und Auffang-Bericht.
found = [s for s in re.findall(r"<scenario>.*?</scenario>", text, re.S) if "<name>EN16931 XRechnung (CII)</name>" in s]
assert len(found) == 1, "Szenario nicht gefunden"
out = text[:text.index("<scenario>")] + found[0] + "\n" + text[text.index("<noScenarioReport>"):]
for key, value in {"xrechnung.version": "3.0.2", "build.date": "2026-08-31",
                   "xrechnung.spec.id": "urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0"}.items():
    out = out.replace("@%s@" % key, value)
open(sys.argv[2], "w", encoding="utf-8").write(out)
PY

validate() { # Berichtsordner, Dateien … -> Rückgabe des Prüfers (0 = alle angenommen)
  local out="$1"; shift
  java -cp "$WORK/programm/lib/*" de.kosit.validationtool.cmd.CommandLineApplication -s "$C/scenarios.xml" -r "$C" -o "$out" "$@"
}

shopt -s nullglob
FILES=("$IN"/*.xml)
[ "${#FILES[@]}" -gt 0 ] || { echo "Keine XML-Dateien in $IN" >&2; exit 2; }

# 3. Gegenprobe: Eine verfälschte Datei MUSS abgelehnt werden, sonst prüft der Aufbau nichts.
python3 -I - "${FILES[0]}" "$WORK/gegenprobe" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
for name, bad in {"falsche-summe": re.sub(r"(<ram:GrandTotalAmount>)[^<]*", r"\g<1>123456.78", text),
                  "falsches-element": text.replace("ram:CityName", "ram:Stadt")}.items():
    assert bad != text, name
    open(f"{sys.argv[2]}/{name}.xml", "w", encoding="utf-8").write(bad)
PY
for bad in "$WORK"/gegenprobe/*.xml; do
  if validate "$WORK/gegenprobe" "$bad" > "$WORK/gegenprobe/$(basename "$bad" .xml).log" 2>&1; then
    echo "Gegenprobe $(basename "$bad") wurde angenommen: Die Prüfung greift nicht." >&2; exit 1
  fi
  grep -q "Rejected: *1" "$WORK/gegenprobe/$(basename "$bad" .xml).log" || { cat "$WORK/gegenprobe/$(basename "$bad" .xml).log" >&2; exit 1; }
done

# 4. Die Dateien der App. Berichte je Datei (XML und HTML) liegen im Berichtsordner.
status=0; validate "$WORK/berichte" -h "${FILES[@]}" || status=$?
echo "Berichte: $WORK/berichte"
exit "$status"
