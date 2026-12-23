#!/bin/bash
# Nur im Prüfzweig: kleinstes unterstütztes iPhone.
RT=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and "iOS" in r["identifier"]][-1])')
ID=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; print(next((d["udid"] for v in json.load(sys.stdin)["devices"].values() for d in v if d["name"]=="Klein"),""))')
[ -n "$ID" ] || ID=$(xcrun simctl create Klein com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation "$RT")
echo "$ID"
