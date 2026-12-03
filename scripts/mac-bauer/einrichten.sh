#!/bin/bash
# Richtet den Mac-Bauer als Hintergrunddienst des angemeldeten Benutzers ein (kein sudo).
# Aufruf: scripts/mac-bauer/einrichten.sh          (Schlüssel wird abgefragt, Eingabe bleibt unsichtbar)
#         scripts/mac-bauer/einrichten.sh --ohne-schluessel
set -euo pipefail
BASIS="$HOME/Claude/mac-bauer"; mkdir -p "$BASIS"
cp "$(dirname "$0")/mac-bauer.sh" "$BASIS/mac-bauer.sh"; chmod +x "$BASIS/mac-bauer.sh"
if [ "${1:-}" != "--ohne-schluessel" ]; then
  read -rsp "GitHub-Schlüssel einfügen (Cmd + V), dann Enter: " t; echo
  [ -n "$t" ] && security add-generic-password -U -s neue-app-mac-bauer -a github -w "$t"
  unset t
fi
# Festes Simulator-Gerät für die Bauten anlegen, falls es fehlt (neueste iOS-Laufzeit).
if ! xcrun simctl list devices available | grep -q "iPhone 18 Pro ("; then
  RT=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; r=[x for x in json.load(sys.stdin)["runtimes"] if x["platform"]=="iOS" and x["isAvailable"]]; print(r[-1]["identifier"] if r else "")')
  [ -n "$RT" ] && xcrun simctl create "iPhone 18 Pro" com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro "$RT" >/dev/null && echo "Simulator iPhone 18 Pro angelegt."
fi
PLIST="$HOME/Library/LaunchAgents/de.neue-app.mac-bauer.plist"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>de.neue-app.mac-bauer</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$BASIS/mac-bauer.sh</string></array>
  <key>StartInterval</key><integer>60</integer>
  <key>RunAtLoad</key><true/>
  <key>LowPriorityIO</key><true/>
  <key>Nice</key><integer>5</integer>
  <key>StandardOutPath</key><string>$BASIS/dienst.log</string>
  <key>StandardErrorPath</key><string>$BASIS/dienst.log</string>
</dict></plist>
PL
launchctl bootout "gui/$(id -u)/de.neue-app.mac-bauer" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Mac-Bauer läuft. Verlauf: $BASIS/verlauf.txt  Abbau: scripts/mac-bauer/entfernen.sh"
