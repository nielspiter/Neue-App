# WW-0172 Wiederwert: UI-Rundgang Foto bis Inserat

| Feld | Inhalt |
| --- | --- |
| Ziel | Der echte Foto-Hauptweg im Simulator als Beleg (Bewertung 23:38 Nr. 9 teilweise): Stapel → Zustimmung → Auslöser (`-qaShutter`, Kern-PR 526) → Auswertung mit Beispiel-Ergebnis → Ergebnis → Weitergeben bis Vorschau oder Börsen-Hilfe; Tipps gezählt (Grenze 8), Zeile „QA-TIPPS“ im Log, Bildschirmfotos als Anhänge `privat-ablauf-*`. Die Fotoliste kann nicht tippen, darum eigenes UI-Test-Ziel `WiederwertUITests` mit eigenem Schema (Muster GainPlate D6). |
| Abnahmekriterien | Normale CI unverändert; Nachweis-Lauf mit dem UI-Ziel nur im Wegwerf-Zweig im Test-Schema; nur `Apps/Wiederwert`; Kern unverändert. |
| Eingaben | Auftrag Steuerung 9.12. 00:39 UTC; Kern-PR 526 |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | Kern-PR 526 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | PR 536, Nachweis-Lauf 48205473612 grün: „QA-TIPPS 4: Teil fotografieren → Einverstanden → Foto aufnehmen → Inserat weitergeben“ (erster Lauf 48202720389 rot durch Testfehler, behoben); eingemischt (09.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
