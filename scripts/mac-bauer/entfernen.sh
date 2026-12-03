#!/bin/bash
# Entfernt den Mac-Bauer vollständig: Dienst, Schlüssel, Arbeitsordner (ein Befehl).
launchctl bootout "gui/$(id -u)/de.neue-app.mac-bauer" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/de.neue-app.mac-bauer.plist"
security delete-generic-password -s neue-app-mac-bauer -a github >/dev/null 2>&1 || true
rm -rf "$HOME/Claude/mac-bauer"
echo "Mac-Bauer entfernt."
