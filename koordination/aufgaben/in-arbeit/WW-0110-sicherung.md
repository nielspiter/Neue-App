# WW-0110 Wiederwert: Sicherung des Stapels als Datei und Einlesen (lokal)

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll F8: Export als Datei (Angaben plus Fotos) über Teilen, Einlesen über Dateiauswahl, ohne Server; Test auf Datenverlust. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 26). |
| Klasse und Modell | L (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | Zweig claude/konto1-ww-0110 (Opus), Tests `WW0110BackupTests` (6, darunter Hin und zurück ohne Verlust und Feld-Abgleich mit `Models.swift`); Wegwerf-Lauf läuft. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
