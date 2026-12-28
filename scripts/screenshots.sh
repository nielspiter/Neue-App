#!/bin/bash
# Baut eine App für den Simulator und macht Bildschirmfotos der wichtigsten Ansichten.
# Aufruf: scripts/screenshots.sh <AppOrdner> <Ausgabeordner>
set -euo pipefail
APP=$1; OUT=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUNDLE=$(grep -m1 "PRODUCT_BUNDLE_IDENTIFIER:" "$ROOT/Apps/$APP/project.yml" | awk '{print $2}')
mkdir -p "$OUT"
cd "$ROOT/Apps/$APP"

# Ein simctl-Aufruf kann ohne Ende hängen (27.12.: Foto 43, dann 105 Min Stillstand bis zum Abbruch). Darum hat jeder eine Frist
# (perl statt „timeout“, das macOS nicht mitbringt). Danach liegt das Kennzeichen da, alle weiteren Aufrufe dieses Fotos
# entfallen, und die Schleife unten startet den Simulator neu und nimmt das Foto noch einmal auf.
HAENGT="$RUNNER_TEMP/simctl-haengt-$$"
rm -f "$HAENGT"
xcrun() {
  [ -e "$HAENGT" ] && return 0
  local rc=0
  perl -e 'alarm shift @ARGV; exec @ARGV or exit 127' "${XCRUN_FRIST:-60}" xcrun "$@" || rc=$?
  if [ "$rc" -eq 142 ]; then echo "simctl hängt: $*" >&2; touch "$HAENGT"; return 0; fi
  return "$rc"
}
neustart() {
  rm -f "$HAENGT"
  local XCRUN_FRIST=300
  xcrun simctl shutdown "$SIM" 2>/dev/null || true
  xcrun simctl boot "$SIM" 2>/dev/null || true
  xcrun simctl bootstatus "$SIM" -b >/dev/null || true
  xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  xcrun simctl ui "$SIM" appearance "$AUSSEHEN" || true
  sleep "${SHOT_SETTLE_SECONDS:-25}"
}
AUSSEHEN=light
SIM=$("$ROOT/scripts/pick_simulator.sh")
xcrun simctl boot "$SIM" 2>/dev/null || true
# SHOT_APP = Pfad zu einer schon gebauten App (.app für den Simulator): dann nicht selbst bauen.
# So baut ein Foto-Lauf mit mehreren Macs nur einmal (screenshots.yml, Job „App für Fotos bauen“).
APP_PATH="${SHOT_APP:-}"
if [ -z "$APP_PATH" ]; then
  xcodegen generate >/dev/null
  XCRUN_FRIST=900 xcrun simctl bootstatus "$SIM" -b >/dev/null
  xcodebuild build -project "$APP.xcodeproj" -scheme "$APP" -destination "id=$SIM" \
    -derivedDataPath "$RUNNER_TEMP/dd-$APP" CODE_SIGNING_ALLOWED=NO -quiet
  APP_PATH="$RUNNER_TEMP/dd-$APP/Build/Products/Debug-iphonesimulator/$APP.app"
fi
export XCRUN_FRIST=900
xcrun simctl bootstatus "$SIM" -b >/dev/null
for bereich in com.apple.keyboard.preferences com.apple.Preferences com.apple.InputModePreferences -g; do
  for k in DidShowContinuousPathIntroduction DidShowGestureKeyboardIntroduction KeyboardDidShowProductivityTutorial DidShowOneHandedKeyboardIntroduction; do
    xcrun simctl spawn "$SIM" defaults write "$bereich" "$k" -bool true || true
  done
done
xcrun simctl install "$SIM" "$APP_PATH"
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true

[ -e "$HAENGT" ] && { echo "::error::Der Simulator startet nicht."; exit 1; }
XCRUN_FRIST=60

# Einmal starten und wieder beenden: Sonst zeigt das erste Foto oben links "◀ andere App",
# weil der Simulator die App aus einer anderen heraus geöffnet hat.
xcrun simctl launch "$SIM" "$BUNDLE" >/dev/null 2>&1 || true
sleep 3
xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
# Ein frisch gestarteter Simulator blendet nach kurzer Zeit eine Systemmeldung ein ("Ready for Apple Intelligence").
# Abwarten, bis sie gekommen und wieder verschwunden ist, damit sie auf keinem Foto den oberen Rand verdeckt.
sleep "${SHOT_SETTLE_SECONDS:-25}"

# Leer = PNG unter 60 KB oder, mit sichtbarer Statusleiste, als JPG (wie in der CI: Qualität 60, 900 px) unter 12 KB.
# Leere Fotos mit Statusleiste waren als JPG genau 8838 Byte, echte Ansichten deutlich größer.
leer() {
  [ "$(wc -c < "$1")" -lt 60000 ] && return 0
  local t; t=$(mktemp -t leer).jpg
  sips -s format jpeg -s formatOptions 60 -Z 900 "$1" --out "$t" >/dev/null 2>&1 || { rm -f "$t"; return 1; }
  local n; n=$(wc -c < "$t"); rm -f "$t"
  [ "$n" -lt 12000 ]
}

# Die Meldung kommt manchmal erst später. Darum jedes Foto prüfen (Texterkennung im oberen Rand)
# und neu aufnehmen, wenn sie darauf liegt. Lässt sich der Prüfer nicht bauen, geht es ohne ihn weiter.
BANNER_CHECK="$RUNNER_TEMP/banner_check"
[ -x "$BANNER_CHECK" ] || swiftc -O "$ROOT/scripts/banner_check.swift" -o "$BANNER_CHECK" 2>/dev/null || BANNER_CHECK=""

# Wartet, bis die Ansicht ruhig steht: mindestens 2 s, dann vier gleiche, nicht leere Bilder in Folge
# (alle ~0,4 s geprüft), höchstens $1 Sekunden. Steht sie dann noch nicht, sagt das Protokoll es: Das Foto kann mitten in einer Bewegung sein. Spart je Foto meist 3–6 s gegenüber festen Wartezeiten.
RUHIG_TMP=$(mktemp -t ruhig).png
ruhig() {
  local max=$1 prev="" same=0 start=$SECONDS h
  sleep 2
  while [ $((SECONDS - start)) -lt "$max" ]; do
    if xcrun simctl io "$SIM" screenshot "$RUHIG_TMP" >/dev/null 2>&1 && [ "$(wc -c < "$RUHIG_TMP")" -ge 60000 ]; then
      h=$(md5 -q "$RUHIG_TMP" 2>/dev/null || md5sum "$RUHIG_TMP" | cut -d' ' -f1)
      if [ "$h" = "$prev" ]; then same=$((same + 1)); [ "$same" -ge 3 ] && return 0; else same=0; fi
      prev=$h
    fi
    sleep 0.4
  done
  # Auf einem langsamen Mac reichen 15 s nicht für vier Bilder: Zwei gleiche am Ende genügen dann.
  [ "$same" -ge 1 ] && return 0
  echo "::warning::$APP-${name:-?}: Ansicht nach $max s noch nicht ruhig, Foto kann mitten in einer Bewegung sein"
}

shot() {
  local name=$1; shift
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  local alt; alt=$(xcrun simctl get_app_container "$SIM" "$BUNDLE" data 2>/dev/null || true)
  [ -n "$alt" ] && rm -f "$alt/tmp/shot-result-ready"
  xcrun simctl launch "$SIM" "$BUNDLE" -AppleLanguages "(de)" -AppleLocale de_DE "$@" >/dev/null
  # Warten, bis die Ansicht steht (statt fest 7 s, höchstens 15 s). Analyse-Fotos behalten die feste Zeit (11 s),
  # weil der Analyse-Moment selbst kurz stillstehen kann.
  case " $* " in *" -shotScan "*) sleep 11 ;; *) ruhig 15 ;; esac
  # Fotos mit Analyse (-shotScan): nicht auf Zeit vertrauen, sondern auf das Kennzeichen der App warten
  # (Datei `shot-result-ready`, legt der Kern an, sobald das Ergebnis zu sehen ist). Fotos, die absichtlich
  # vor dem Ergebnis anhalten (Zustimmung, Bestätigen, Schwärzen), warten nur die übliche Zeit.
  local wartet_auf_ergebnis=""
  case " $* " in
    *" -shotConsent "*|*" -shotConfirm "*) ;;
    *" -shotScan "*) case "$name" in *ergebnis*) wartet_auf_ergebnis=1 ;; esac ;;
  esac
  local fertig=""
  if [ -n "$wartet_auf_ergebnis" ]; then
    local box; box=$(xcrun simctl get_app_container "$SIM" "$BUNDLE" data 2>/dev/null || true)
    for _ in $(seq 1 20); do
      if [ -n "$box" ] && [ -f "$box/tmp/shot-result-ready" ]; then fertig=1; break; fi
      sleep 1
    done
    if [ -n "$fertig" ]; then sleep 1.5; fi
  fi
  xcrun simctl io "$SIM" screenshot "$OUT/$APP-$name.png" >/dev/null
  # Wächter: Ein Foto namens „ergebnis" darf nicht den Analyse-Moment zeigen. Fehlt das Kennzeichen und ist das
  # Foto auffällig klein (Analyse-Moment: rund 20 KB, Ergebnis: über 35 KB), wird es in `ergebnis-fehlt.txt` vermerkt und die CI macht den Lauf rot.
  if [ -n "$wartet_auf_ergebnis" ] && [ -z "$fertig" ]; then
    {
      local t; t=$(mktemp -t erg).jpg
      sips -s format jpeg -s formatOptions 60 -Z 900 "$OUT/$APP-$name.png" --out "$t" >/dev/null 2>&1 || true
      local n; n=$(wc -c < "$t" 2>/dev/null || echo 99999); rm -f "$t"
      if [ "$n" -lt 30000 ]; then
        echo "::error::$APP-$name zeigt vermutlich noch den Analyse-Moment statt des Ergebnisses (kein Kennzeichen, Foto nur $n Bytes)."
        echo "$APP-$name" >> "$OUT/ergebnis-fehlt.txt"
      else
        echo "::warning::$APP-$name: Ergebnis-Kennzeichen kam nicht (eigener Ablauf der App?), Foto wirkt aber gefüllt."
      fi
    }
  fi
  # Ein leeres Foto (einfarbige Fläche, evtl. mit Statusleiste) ist klein. Dann war die Ansicht noch nicht da:
  # einmal länger warten und neu aufnehmen. Bleibt es leer, deutlich melden (App abgestürzt oder Ansicht hängt).
  if leer "$OUT/$APP-$name.png"; then
    sleep 8
    xcrun simctl io "$SIM" screenshot "$OUT/$APP-$name.png" >/dev/null
    if leer "$OUT/$APP-$name.png"; then
      if xcrun simctl spawn "$SIM" launchctl list 2>/dev/null | grep -q "$BUNDLE"; then state="App läuft, Ansicht bleibt leer"; else state="App läuft nicht mehr (Absturz beim Start mit diesen Argumenten?)"; fi
      echo "::warning::Leeres Bildschirmfoto $APP-$name ($*): $state"
      # Ursache messen: Rechnet die App ununterbrochen (Endlosschleife in der Ansicht) oder ruht sie (Aussetzer des Simulators)?
      # Danach einmal frisch starten und neu aufnehmen. Die Warnung oben bleibt stehen, auch wenn der zweite Versuch gelingt.
      local pid; pid=$(xcrun simctl spawn "$SIM" launchctl list 2>/dev/null | grep "$BUNDLE" | awk '{print $1}' | head -1 || true)
      case "$pid" in
        ''|*[!0-9]*) ;;
        *)
          echo "Leeres Foto $APP-$name: Rechenlast der App (Prozent, Laufzeit): $(ps -o %cpu=,time= -p "$pid" 2>/dev/null || true)"
          local probe; probe=$(mktemp -t probe)
          sample "$pid" 2 -mayDie -file "$probe" >/dev/null 2>&1 || true
          echo "::group::Leeres Foto $APP-$name: Was die App gerade tut"
          head -n 90 "$probe" 2>/dev/null | cut -c1-200 || true
          echo "::endgroup::"
          rm -f "$probe" ;;
      esac
      xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
      xcrun simctl launch "$SIM" "$BUNDLE" -AppleLanguages "(de)" -AppleLocale de_DE "$@" >/dev/null || true
      sleep 10
      xcrun simctl io "$SIM" screenshot "$OUT/$APP-$name.png" >/dev/null
      if leer "$OUT/$APP-$name.png"; then echo "::warning::$APP-$name bleibt auch nach frischem Start leer"; else echo "$APP-$name: nach frischem Start gefüllt"; fi
    fi
  fi
  if [ -n "$BANNER_CHECK" ]; then
    for _ in 1 2 3; do
      "$BANNER_CHECK" "$OUT/$APP-$name.png" || break
      echo "Systemmeldung auf $APP-$name, nehme neu auf"
      sleep 8
      xcrun simctl io "$SIM" screenshot "$OUT/$APP-$name.png" >/dev/null
    done
    if "$BANNER_CHECK" "$OUT/$APP-$name.png"; then echo "::warning::Systemmeldung liegt weiter auf $APP-$name"; fi
  fi
  echo "Foto: $APP-$name"
}

# Welche Fotos? Jede App kann eine eigene Liste in Apps/<App>/screenshots.txt haben
# (je Zeile: Name und Startargumente; "dark"/"light" schaltet das Aussehen um).
LIST="$ROOT/Apps/$APP/screenshots.txt"
[ -f "$LIST" ] || LIST="$ROOT/scripts/screenshots.default.txt"
# Auswahl (F1): SHOT_FILTER = Namensanfänge, durch Komma getrennt (z. B. "3s,4-"); leer oder "alle" = alle Fotos.
# Aufteilen (F3): SHOT_PART = "k/n" macht nur jedes n-te Foto ab Nummer k (für mehrere Macs gleichzeitig).
FILTER="${SHOT_FILTER:-}"; [ "$FILTER" = "alle" ] && FILTER=""
PART_K=1; PART_N=1
if [[ "${SHOT_PART:-}" =~ ^([0-9]+)/([0-9]+)$ ]]; then PART_K=${BASH_REMATCH[1]}; PART_N=${BASH_REMATCH[2]}; fi
NR=0
gewaehlt() {  # $1 = Fotoname; zählt mit und sagt, ob dieses Foto in diesem Lauf dran ist
  if [ -n "$FILTER" ]; then
    local hit="" p
    IFS=',' read -ra pats <<< "$FILTER"
    for p in "${pats[@]}"; do p=$(echo "$p" | xargs); [ -n "$p" ] && [[ "$1" == "$p"* ]] && hit=1; done
    [ -n "$hit" ] || return 1
  fi
  NR=$((NR + 1))
  [ $(( (NR - 1) % PART_N + 1 )) -eq "$PART_K" ]
}

# Liste über Kanal 3 lesen: ein simctl-Aufruf, der die Standardeingabe liest, kann sonst Zeilen verschlucken.
while read -r name args <&3; do
  case "$name" in
    ""|\#*) continue ;;
    dark|light) AUSSEHEN=$name; xcrun simctl ui "$SIM" appearance "$name"; continue ;;
  esac
  gewaehlt "$name" || continue
  echo "$(date +%H:%M:%S) Foto $name"  # Zeitzeile: zeigt, wo ein Lauf hängen bleibt
  # shellcheck disable=SC2086
  shot "$name" $args
  if [ -e "$HAENGT" ]; then
    echo "::warning::simctl hing bei $APP-$name: Simulator neu gestartet, Foto noch einmal"
    rm -f "$OUT/$APP-$name.png"
    neustart
    # shellcheck disable=SC2086
    shot "$name" $args
    # Hängt er noch einmal: ohne dieses Foto weiter, statt ein falsches abzulegen.
    if [ -e "$HAENGT" ]; then echo "::error::$APP-$name fehlt: simctl hing zweimal"; rm -f "$OUT/$APP-$name.png"; neustart; fi
  fi
done 3< "$LIST"
# Belegbild der Bezahlseite mit größter Schrift für jede App, auch wenn ihre eigene Liste keines hat
# (Messlatte: beide Tarife und der Kaufknopf müssen erreichbar sein, nichts bricht mitten im Wort um).
if ! grep -q "showPaywall.*ContentSizeCategory" "$LIST" && gewaehlt "bezahlseite-groesste-schrift"; then
  xcrun simctl ui "$SIM" appearance light
  shot "bezahlseite-groesste-schrift" -shotStage 2 -seedDemo YES -showPaywall YES \
    -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL
fi
xcrun simctl ui "$SIM" appearance light
