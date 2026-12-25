#!/bin/bash
# Nur im Prüfzweig: iPhone 16 (393 x 852) wie im Entwurf.
ID=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; print(next((d["udid"] for v in json.load(sys.stdin)["devices"].values() for d in v if d["name"]=="Entwurf"),""))')
if [ -z "$ID" ]; then
  RT=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS" in r["identifier"]][-1])')
  ID=$(xcrun simctl create Entwurf com.apple.CoreSimulator.SimDeviceType.iPhone-16 "$RT" 2>/dev/null || true)
fi
if [ -n "$ID" ]; then echo "$ID"; exit 0; fi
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
