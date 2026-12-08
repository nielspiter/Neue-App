# WW-0134 Wiederwert: Preis-Vorliebe aus der ersten Einrichtung gilt sofort für das offene Teil

| Feld | Inhalt |
| --- | --- |
| Ziel | Nach der Einrichtung den vorgewählten Preis neu vorwählen, solange noch vorgewählt (Lücke 8). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:22 UTC); Wiederwert-Strang |
| Ergebnis | PR 397, Opus. Wegwerf-Lauf 48010411025 grün, 726 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (dritte Bewertung, Auftrag Koordinator).
