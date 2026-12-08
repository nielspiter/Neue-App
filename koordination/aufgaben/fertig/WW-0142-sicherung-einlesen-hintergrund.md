# WW-0142 Wiederwert: Sicherung: Einlesen im Hintergrund in Teilen speichern; Erstellen ohne gesammelte Teile

| Feld | Inhalt |
| --- | --- |
| Ziel | Einlesen mit eigenem Datenkontext in Paketen speichern; beim Erstellen Teile nicht behalten (Lücke 5). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (außer 0138, der Satz gilt immer); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Neuer App-Code macht die Belegfotos älter: nach dem Einmischen neuer Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0850.md` (Abschnitt 5b). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~08:51 UTC); Wiederwert-Strang |
| Ergebnis | PR 424, Wegwerf-Lauf 48029467509 grün (08.12.); vom Wiederwert-Strang eingemischt (08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (vierte Bewertung).
