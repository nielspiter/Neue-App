# Heimtunnel (Homevia), Lauf 13 (nachgetragen am 28.12.)

- **Stand:** App-Zweig `claude/vpn-leitbild`, 4f9d77ecfe349cac3504e9e6c3402f5cfb5168d1.
- **Prüflauf:** erst CI 52177324171 rot (251 Tests, 3 Fehler in einem Test: verdeckte Punkte des Schlüssels zu breit). In der App behoben (Größe wird gemessen), Test unverändert. Dann CI 52188303401 grün, 251 Tests, 0 Fehler.
- **Fotos:** Lauf 52188564135, 238 Bilder, 95c78d8b1122b1a717e5080d38945a0b43e7321f. Selbst angesehen habe ich rund 20 davon auf Übersichtsbögen, nicht alle.

## Entscheidungen
- Statuszeile der WLAN-Prüfung steht unter Titel und Ortszeile.
- Fertig-Seite: „Fertig“ nur bei stehendem Tunnel, „Im Hintergrund weiter“ beim Verbinden, „Schließen“ bei nur gespeichertem Zugang, „Nach Hause tunneln“ und „Später“ in der Pause oder getrennt.
- Auch bei gescheiterter Aushandlung, unbekannter Adresse und ungültigen Angaben führt der Weg zu „Zugang prüfen“.
- Die Vorführung ignoriert Netzwechsel des Simulators.

## Offen
- Am Gerät ungeprüft (echter Tunnel, echtes iPhone).
