# WW-0136 Wiederwert: Karte „Einnahmen nach Zeitraum“: Überschrift und Umbruch

| Feld | Inhalt |
| --- | --- |
| Ziel | Titel als Überschrift, Betragszeilen bei größter Schrift untereinander (Lücke 10). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0720.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:22 UTC); Wiederwert-Strang |
| Ergebnis | PR 398 (eingemischt), Opus. Wegwerf-Lauf 48010460785 grün, 724 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (dritte Bewertung, Auftrag Koordinator).
