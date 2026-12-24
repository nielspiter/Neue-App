#!/bin/bash
# Gibt die Kennung eines verfügbaren iPhone-Simulators aus.
xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
runtimes = sorted((k for k in devices if "iOS" in k), reverse=True)
for runtime in runtimes:
    for d in devices[runtime]:
        # Das iPhone Duo hat zwei Displays; simctl verlangt dort eine Auswahl und bricht sonst ab.
        if d["name"].startswith("iPhone") and "Duo" not in d["name"]:
            print(d["udid"]); sys.exit(0)
sys.exit("Kein iPhone-Simulator gefunden")
'
