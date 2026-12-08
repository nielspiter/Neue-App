# WW-0127 Wiederwert: Fotos sortieren: „Andere Fotos wählen“ fragt vor dem Ersetzen; Entfernen/Zusammenlegen sichtbar

| Feld | Inhalt |
| --- | --- |
| Ziel | Neue Wahl hängt an oder fragt „Liste ersetzen?“ (kein stiller Datenverlust); Entfernen und Zusammenlegen als sichtbare Knöpfe (Lücke 1). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:21 UTC); Wiederwert-Strang |
| Ergebnis | PR 394, Zweig claude/konto1-ww-0127, Opus. Wegwerf-Lauf 48010045112 grün, 726 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (dritte Bewertung, Auftrag Koordinator).
