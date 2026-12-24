#!/bin/bash
# NUR AUF DEM WEGWERF-ZWEIG: iPhone 16 (393 x 852), damit die Fotos so groß sind wie der Entwurf.
set -e
VORHANDEN=$(xcrun simctl list devices available -j | python3 -c 'import json,sys
print(next((d["udid"] for l in json.load(sys.stdin)["devices"].values() for d in l if d["name"]=="Entwurf 393"),""))')
if [ -n "$VORHANDEN" ]; then echo "$VORHANDEN"; exit 0; fi
LAUFZEIT=$(xcrun simctl list runtimes available -j | python3 -c 'import json,sys
r=[x for x in json.load(sys.stdin)["runtimes"] if "iOS" in x["identifier"]]
print(sorted(r,key=lambda x:[int(t) for t in x["version"].split(".")])[-1]["identifier"])')
xcrun simctl create "Entwurf 393" com.apple.CoreSimulator.SimDeviceType.iPhone-16 "$LAUFZEIT"
