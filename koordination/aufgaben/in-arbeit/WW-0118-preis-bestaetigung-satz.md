# WW-0118 Wiederwert: Weitergeben bestätigt den vorgewählten Preis still

| Feld | Inhalt |
| --- | --- |
| Ziel | Solange vorgewählt: Zeile „Du bestätigst damit den Preis …“ über dem Knopf (auch bei größter Schrift); Bestätigung erst beim echten Teilen bzw. Kopieren; Abnahme-Test über Stapel, Summe, CSV, Vorschau (Lücke 2). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:18 UTC); Wiederwert-Strang |
| Ergebnis | PR 379 (eingemischt), Zweig claude/konto1-ww-0118, Opus. Wegwerf-Lauf 48001268016 grün, 699 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
