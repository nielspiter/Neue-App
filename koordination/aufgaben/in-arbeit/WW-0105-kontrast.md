# WW-0105 Wiederwert: Kontrast – Zahl-Filter, Zuschnitt-Hinweis, Ton-Farben im Test, Leiste

| Feld | Inhalt |
| --- | --- |
| Ziel | Gewählter Zahl-Filter mit ausreichendem Kontrast (≥ 4,5:1), Zuschnitt-Hinweis in quietText, Ton-Farben (open/quiet/good) hell und dunkel im Kontrast-Test, feste Ergebnis-Leiste in Hintergrundfarbe der neuen Oberfläche. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 13, 14, 27, 30). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 352 (https://github.com/nielspiter/Neue-App/pull/352), Zweig claude/konto1-ww-0105, Opus. Wegwerf-Lauf 47979363798 grün, 631 Tests (`WW0105ToneContrastTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
