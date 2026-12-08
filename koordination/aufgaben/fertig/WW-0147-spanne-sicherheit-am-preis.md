# WW-0147 Wiederwert: Spanne und Sicherheitsstufe am Preis aus der Orientierung (A7)

| Feld | Inhalt |
| --- | --- |
| Ziel | Steht ein Preis aus der groben Orientierung (vorgewählt oder mit einem Tipp übernommen), steht gleich darunter „Spanne etwa 20–35 € · Mittel sicher: Marke nicht sicher erkannt“ (`Selling.confidence`, `confidenceReason`). Eigene Preise bleiben ohne Spanne. Messlatte A7 („Spanne und Sicherheitsstufe statt einer scheingenauen Zahl“). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf grün vor dem PR; PR erst nach Abschluss des Fotolaufs 48032125034 (Koordinator). |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Bewertung 08:50 (A7 teilweise: vorgewählt wird eine Einzelzahl). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | auf WW-0145 gestapelt (gleiche Dateien) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 433, Wegwerf-Lauf 48032642938 grün (08.12.); vom Wiederwert-Strang eingemischt (08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (aus der Messlatte abgeleitet).
