# WW-0086 Wiederwert: Inserat ändern und löschen, Änderungen gehen an die Börse (Erste Fassung, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Geänderte Angaben (Preis, Text, Fotos) und Löschen über denselben Weg an die Börse geben (Kleinanzeigen im App-Fenster, eBay über die Schnittstelle), Nutzer bestätigt selbst; Status je Anzeige aktualisieren. Grundlage: `docs/branche/zugang2/Wiederwert-fahrplan.html` (To-do „Erste Fassung (Kleinanzeigen und eBay)“), Richtung Niels 7.12.: Übergabe wie clasify im App-Fenster, auf eigene Verantwortung des Nutzers. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; keine Passwörter, kein Server-Speicher, Sitzung nur auf dem Gerät. X-Prüfung. Wegwerf-Lauf `claude/zugang2-ww-0086-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR, wo Code betroffen ist. |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3 bzw. aktueller Kopf; Bitte Zugang 2 an die Steuerung 7.12. ~20:20 UTC. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach WW-0083 und WW-0085; bis dahin WARTEN – Wiederwert vor GainPlate bei Engpass |
| Bearbeiter und Prüfer | Zugang 2; Wiederwert-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 07.12.2026 20:49 UTC. Eigener Zweig `claude/zugang2-ww-0086`, PR nach `claude/project-thread-e4wcma`.
