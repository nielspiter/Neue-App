# WW-0141 Wiederwert: Fotos sortieren: kein Ladewettlauf beim Start, letzte Änderung sichern

| Feld | Inhalt |
| --- | --- |
| Ziel | Wahl erst nach dem Laden zusammenführen; beim Verlassen/Hintergrund sofort speichern (Lücke 4). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (außer 0138, der Satz gilt immer); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Neuer App-Code macht die Belegfotos älter: nach dem Einmischen neuer Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0850.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~08:51 UTC); Wiederwert-Strang |
| Ergebnis | PR 423, Wegwerf-Lauf 48029460324 grün (08.12.); Zusammenführen durch den Wiederwert-Strang |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (vierte Bewertung).
