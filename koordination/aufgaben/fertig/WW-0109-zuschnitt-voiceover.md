# WW-0109 Wiederwert: Zuschnitt mit VoiceOver bedienbar

| Feld | Inhalt |
| --- | --- |
| Ziel | Rahmen mit einstellbarer Größe und Verschieben als VoiceOver-Aktionen, Griffe mit Namen je Ecke. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 15). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 372 (https://github.com/nielspiter/Neue-App/pull/372), Zweig claude/konto1-ww-0109, Opus. Wegwerf-Lauf 47982375646 grün, 655 Tests (`WW0109CropVoiceOverTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
