#!/bin/bash
# Nur im Prüfzweig: kein Einführungsbild über der Tastatur.
vorbereiten() {
  for g in "$HOME"/Library/Developer/CoreSimulator/Devices/*/data; do
    mkdir -p "$g/Library/Preferences"
    defaults write "$g/Library/Preferences/com.apple.keyboard.preferences.plist" DidShowContinuousPathIntroduction -bool true
  done
} >/dev/null 2>&1
vorbereiten || true
# Nur im Prüfzweig: Teil 2 und 3 der Fotos auf dem kleinsten iPhone.
if [[ "${SHOT_PART:-}" == 2/* || "${SHOT_PART:-}" == 3/* ]]; then
  ID=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; print(next((d["udid"] for v in json.load(sys.stdin)["devices"].values() for d in v if d["name"]=="Klein"),""))')
  RT=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS" in r["identifier"]][-1])')
  [ -n "$ID" ] || ID=$(xcrun simctl create Klein com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation "$RT")
  vorbereiten || true
  echo "$ID"; exit 0
fi
# Gibt die Kennung eines verfügbaren iPhone-Simulators aus.
xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
runtimes = sorted((k for k in devices if "iOS" in k), reverse=True)
for runtime in runtimes:
    for d in devices[runtime]:
        if d["name"].startswith("iPhone"):
            print(d["udid"]); sys.exit(0)
sys.exit("Kein iPhone-Simulator gefunden")
'
