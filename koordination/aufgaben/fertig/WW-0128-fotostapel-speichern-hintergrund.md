# WW-0128 Wiederwert: Warteschlange im Hintergrund speichern und laden

| Feld | Inhalt |
| --- | --- |
| Ziel | `PhotoStackStore` im Hintergrund, entprellt; Fotos als einzelne Dateien statt einem großen JSON (Lücke 2). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md` (Abschnitt 5b). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:21 UTC); Wiederwert-Strang |
| Ergebnis | PR 395 (gestapelt auf 0127), Opus. Wegwerf-Lauf 48010050475 grün, 729 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (dritte Bewertung, Auftrag Koordinator).
