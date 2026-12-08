# WW-0129 Wiederwert: Sicherung: Fotos stückweise lesen, eigener Fehlertext beim Erstellen

| Feld | Inhalt |
| --- | --- |
| Ziel | Felder je Teil im Hintergrund lesen statt alles vorab; Einlesen stückweise; Fehlertext „Sicherung konnte nicht erstellt werden“ (Lücke 3). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md` (Abschnitt 5b). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:22 UTC); Wiederwert-Strang |
| Ergebnis | PR 393, Opus. Wegwerf-Lauf 48010163430 grün, 726 Tests. Rest: Einlesen noch nicht stückweise. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (dritte Bewertung, Auftrag Koordinator).
